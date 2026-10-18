// Generates Dart model classes from the wire types in tool/wire_types.ts.
// Usage: node tool/gen_models.cjs tool/wire_types.ts lib/data/models.g.dart
const ts = require(require("path").resolve(__dirname, "node_modules/typescript"));
const fs = require("fs");

const [, , src, out] = process.argv;
const sf = ts.createSourceFile(src, fs.readFileSync(src, "utf8"), ts.ScriptTarget.Latest, true);

const interfaces = new Map(); // name -> members
const aliases = new Map(); // name -> TypeNode
sf.forEachChild((n) => {
  if (ts.isInterfaceDeclaration(n) && !n.typeParameters) interfaces.set(n.name.text, n.members);
  if (ts.isTypeAliasDeclaration(n)) aliases.set(n.name.text, n.type);
});

const INT_HINT = /(^id$|_id$|^count$|_count$|^alias_no$|_no$|^sort_order$|^lot_number$|seconds|^extension_count$|^bid_count$|^bidder_count$|^duration_days$|^humidity$|^rain_chance$|^rating$|^runs_|^run_no$|^current_page$|^last_page$|^per_page$|^total$|^image_width$|^image_height$|^lot_interval_seconds$|^horsepower$|^year$|^experience_years$|^radius_km$|^service_radius_km$|^watchers_count$|^message_count$|^unread_count$|_remaining$|_by$|_ids$|^listings_pending$|^approvals_pending$|^support_awaiting$|_attention$|^position$|^offers_count$|^tractor_strikes$|^tractors$|^dates_proposed_by$|^orders_last_90d$|^season_months$)/;

const extraClasses = [];
const extraNames = { has: (n) => extraClasses.some(([x]) => x === n) };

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
  const nullable = (f) => f.d.t.endsWith("?") || f.d.t === "dynamic";
  const base = (t) => t.replace(/\?$/, "");
  // Collections and untyped values compare deeply; the rest with ==.
  const deep = (f) => /^(List|Map)</.test(base(f.d.t)) || f.d.t === "dynamic";

  let s = `@immutable\nclass ${name} {\n`;
  s += `  const ${name}({\n${fields.map((f) => `    ${nullable(f) ? "" : "required "}this.${f.prop},`).join("\n")}\n  });\n\n`;
  for (const f of fields) {
    for (const l of f.doc) s += `  /// ${l}\n`;
    s += `  final ${f.d.t} ${f.prop};\n`;
  }

  // fromJson: lenient readers, so a harmless shape difference never throws.
  s += `\n  factory ${name}.fromJson(Map<String, dynamic> j) => ${name}(\n`;
  for (const f of fields) {
    const e = `j['${f.key}']`;
    const expr = f.d.t === "dynamic" ? e : f.d.t.endsWith("?") ? `${e} == null ? null : ${f.d.parse(e)}` : f.d.parse(e);
    s += `        ${f.prop}: ${expr},\n`;
  }
  s += `      );\n\n`;

  // toJson: the wire shape back (used to patch a model with realtime fields).
  const jsonOf = (f) => {
    const t = base(f.d.t);
    const q = f.d.t.endsWith("?") ? "?" : "";
    if (f.d.model) return `${f.prop}${q}.toJson()`;
    const listOf = t.match(/^List<(\w+)>$/);
    if (listOf && (interfaces.has(listOf[1]) || extraNames.has(listOf[1]) || listOf[1] === "PromoBanner"))
      return `${f.prop}${q}.map((e) => e.toJson()).toList()`;
    return f.prop;
  };
  s += `  Map<String, dynamic> toJson() => {\n${fields.map((f) => `        '${f.key}': ${jsonOf(f)},`).join("\n")}\n      };\n\n`;

  // copyWith: an omitted argument keeps the value; passing null clears it.
  if (fields.length) {
    s += `  ${name} copyWith({\n${fields.map((f) => `    Object? ${f.prop} = _unset,`).join("\n")}\n  }) =>\n      ${name}(\n`;
    s += fields.map((f) => `        ${f.prop}: identical(${f.prop}, _unset) ? this.${f.prop} : ${f.prop} as ${f.d.t},`).join("\n");
    s += `\n      );\n\n`;
  }

  // Value equality, so providers and widgets can tell "same data" apart.
  s += `  @override\n  bool operator ==(Object other) =>\n      identical(this, other) ||\n      other is ${name}`;
  for (const f of fields) s += deep(f) ? ` &&\n          _deep.equals(${f.prop}, other.${f.prop})` : ` &&\n          ${f.prop} == other.${f.prop}`;
  s += `;\n\n`;
  s += `  @override\n  int get hashCode => Object.hashAll([\n${fields.map((f) => `        ${deep(f) ? `_deep.hash(${f.prop})` : f.prop},`).join("\n")}\n      ]);\n}\n`;
  return s;
}

let body = "";
for (const [name, members] of interfaces) {
  if (["Paginated", "Envelope"].includes(name)) continue;
  body += emitClass(name, members) + "\n";
}
// Nested inline object types discovered while emitting (may nest further).
for (let i = 0; i < extraClasses.length; i++) body += emitClass(extraClasses[i][0], extraClasses[i][1]) + "\n";

const header = `// GENERATED from tool/wire_types.ts by tool/gen_models.cjs. Do not edit by hand.
// ignore_for_file: prefer_const_constructors, lines_longer_than_80_chars

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show immutable;

import 'json.dart';

const _deep = DeepCollectionEquality();
const Object _unset = Object();

`;
// Wire types whose names clash with Flutter widgets get a prefix.
const RENAME = { Banner: "PromoBanner" };
let dart = header + body;
for (const [from, to] of Object.entries(RENAME)) dart = dart.replace(new RegExp(`\\b${from}\\b`, "g"), to);
fs.writeFileSync(out, dart);
console.log(`wrote ${interfaces.size - 2 + extraClasses.length} classes to ${out}`);
