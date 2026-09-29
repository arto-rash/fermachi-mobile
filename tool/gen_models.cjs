// Generates Dart model classes from the RN app's wire types (mobile/lib/types.ts).
// Usage: node gen_models.cjs <types.ts> <out.dart>
const ts = require(require("path").resolve(process.env.TS_PATH || "../mobile/node_modules/typescript"));
const fs = require("fs");

const [, , src, out] = process.argv;
const sf = ts.createSourceFile(src, fs.readFileSync(src, "utf8"), ts.ScriptTarget.Latest, true);

const interfaces = new Map(); // name -> members
const aliases = new Map(); // name -> TypeNode
sf.forEachChild((n) => {
  if (ts.isInterfaceDeclaration(n) && !n.typeParameters) interfaces.set(n.name.text, n.members);
  if (ts.isTypeAliasDeclaration(n)) aliases.set(n.name.text, n.type);
});

const INT_HINT = /(^id$|_id$|^count$|_count$|^alias_no$|_no$|^sort_order$|^lot_number$|seconds|^extension_count$|^bid_count$|^bidder_count$|^duration_days$|^humidity$|^rain_chance$|^rating$|^runs_|^run_no$|^current_page$|^last_page$|^per_page$|^total$|^image_width$|^image_height$|^lot_interval_seconds$|^watchers_count$|^message_count$|^unread_count$|_remaining$|_by$|_ids$)/;

const extraClasses = [];

function pascal(s) {
  return s.replace(/(^|_)(\w)/g, (_, __, c) => c.toUpperCase());
}

/** Resolve a TS type node to a Dart type descriptor. */
function dartType(node, field, owner) {
  if (!node) return { t: "dynamic", parse: (e) => e };
  // Strip null/undefined from unions.
  if (ts.isUnionTypeNode(node)) {
    const parts = node.types.filter(
      (t) => !(t.kind === ts.SyntaxKind.NullKeyword || (ts.isLiteralTypeNode(t) && t.literal.kind === ts.SyntaxKind.NullKeyword) || t.kind === ts.SyntaxKind.UndefinedKeyword),
    );
    const nullable = parts.length !== node.types.length;
    if (parts.every((p) => ts.isLiteralTypeNode(p) && ts.isStringLiteral(p.literal))) return withNull({ t: "String", parse: (e) => `J.str(${e})` }, nullable);
    if (parts.length === 1) return withNull(dartType(parts[0], field, owner), nullable);
    // string | number (home_lat) → num
    const kinds = new Set(parts.map((p) => p.kind));
    if (kinds.has(ts.SyntaxKind.StringKeyword) && kinds.has(ts.SyntaxKind.NumberKeyword)) return withNull({ t: "double", parse: (e) => `J.dbl(${e})` }, nullable);
    return withNull({ t: "dynamic", parse: (e) => e }, false);
  }
  if (ts.isParenthesizedTypeNode(node)) return dartType(node.type, field, owner);
  switch (node.kind) {
    case ts.SyntaxKind.StringKeyword:
      return { t: "String", parse: (e) => `J.str(${e})` };
    case ts.SyntaxKind.NumberKeyword:
      return INT_HINT.test(field) ? { t: "int", parse: (e) => `J.int_(${e})` } : { t: "double", parse: (e) => `J.dbl(${e})` };
    case ts.SyntaxKind.BooleanKeyword:
      return { t: "bool", parse: (e) => `J.boolean(${e})` };
    case ts.SyntaxKind.UnknownKeyword:
    case ts.SyntaxKind.AnyKeyword:
      return { t: "dynamic", parse: (e) => e };
  }
  if (ts.isLiteralTypeNode(node) && ts.isStringLiteral(node.literal)) return { t: "String", parse: (e) => `J.str(${e})` };
  if (ts.isArrayTypeNode(node)) {
    const inner = dartType(node.elementType, field, owner);
    const innerNN = { ...inner, t: inner.t.replace(/\?$/, "") };
    return { t: `List<${innerNN.t}>`, parse: (e) => `J.list(${e}, (x) => ${innerNN.parse("x")})` };
  }
  if (ts.isTypeReferenceNode(node)) {
    const name = node.typeName.getText();
    if (name === "Record") return { t: "Map<String, dynamic>", parse: (e) => `J.map(${e})` };
    if (name === "Array") return dartType(ts.factory.createArrayTypeNode(node.typeArguments[0]), field, owner);
    if (interfaces.has(name)) return { t: name, parse: (e) => `${name}.fromJson(J.map(${e}))`, model: true };
    if (aliases.has(name)) return dartType(aliases.get(name), field, owner);
    return { t: "dynamic", parse: (e) => e };
  }
  if (ts.isTypeLiteralNode(node)) {
    const name = owner + pascal(field);
    extraClasses.push([name, node.members]);
    return { t: name, parse: (e) => `${name}.fromJson(J.map(${e}))`, model: true };
  }
  return { t: "dynamic", parse: (e) => e };
}

function withNull(d, nullable) {
  if (!nullable || d.t === "dynamic" || d.t.endsWith("?")) return d;
  return { ...d, t: d.t + "?", nullable: true };
}

function camel(s) {
  const c = s.replace(/_(\w)/g, (_, x) => x.toUpperCase());
  return ["default", "new", "is", "in", "class", "enum", "switch", "case"].includes(c) ? c + "_" : c;
}

function emitClass(name, members) {
  const fields = [];
  for (const m of members) {
    if (!ts.isPropertySignature(m)) continue;
    const key = m.name.getText().replace(/^["']|["']$/g, "");
    let d = dartType(m.type, key, name);
    const optional = !!m.questionToken;
    if (optional) d = withNull(d, true);
    const doc = ts.getJSDocCommentsAndTags(m).map((j) => j.getText()).join("\n").replace(/^\s*\/\*\*?|\*\/\s*$/g, "").split("\n").map((l) => l.replace(/^\s*\*\s?/, "").trim()).filter(Boolean);
    fields.push({ key, prop: camel(key), d, doc });
  }
  let s = `class ${name} {\n`;
  s += `  const ${name}({\n${fields.map((f) => `    ${f.d.t.endsWith("?") || f.d.t === "dynamic" ? "" : "required "}this.${f.prop},`).join("\n")}\n    this.raw = const {},\n  });\n\n`;
  for (const f of fields) {
    for (const l of f.doc) s += `  /// ${l}\n`;
    s += `  final ${f.d.t} ${f.prop};\n`;
  }
  s += `\n  /// The JSON this was parsed from; re-parse with a patch to "copy with".\n  final Map<String, dynamic> raw;\n\n`;
  s += `  factory ${name}.fromJson(Map<String, dynamic> j) => ${name}(\n`;
  for (const f of fields) {
    const e = `j['${f.key}']`;
    let expr;
    if (f.d.t === "dynamic") expr = e;
    else if (f.d.t.endsWith("?")) expr = `${e} == null ? null : ${f.d.parse(e)}`;
    else if (f.d.t.startsWith("List<")) expr = f.d.parse(e);
    else if (f.d.model) expr = f.d.parse(e);
    else expr = f.d.parse(e);
    s += `        ${f.prop}: ${expr},\n`;
  }
  s += `        raw: j,\n      );\n\n  Map<String, dynamic> toJson() => raw;\n}\n`;
  return s;
}

let body = "";
for (const [name, members] of interfaces) {
  if (["Paginated", "Envelope"].includes(name)) continue;
  body += emitClass(name, members) + "\n";
}
// Nested inline object types discovered while emitting (may nest further).
for (let i = 0; i < extraClasses.length; i++) body += emitClass(extraClasses[i][0], extraClasses[i][1]) + "\n";

const header = `// GENERATED from mobile/lib/types.ts by tool/gen_models.cjs. Do not edit by hand.
// ignore_for_file: prefer_const_constructors, lines_longer_than_80_chars

import 'json.dart';

`;
// Wire types whose names clash with Flutter widgets get a prefix.
const RENAME = { Banner: "PromoBanner" };
let dart = header + body;
for (const [from, to] of Object.entries(RENAME)) dart = dart.replace(new RegExp(`\\b${from}\\b`, "g"), to);
fs.writeFileSync(out, dart);
console.log(`wrote ${interfaces.size - 2 + extraClasses.length} classes to ${out}`);
