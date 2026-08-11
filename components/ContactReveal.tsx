import { useMutation } from "@tanstack/react-query";
import { Linking, Text, View } from "react-native";
import { Button } from "@/components/ui";
import { useT } from "@/lib/locale";
import { DiscoveryApi } from "@/lib/services";
import { colors, font, spacing } from "@/theme";

/**
 * "Show contact" for an imported listing.
 *
 * The details are fetched on the press, never with the listing: keeping them
 * off the listing payload is what stops the catalogue being harvested for a
 * phone book.
 */
export function ContactReveal({ listingId }: { listingId: number }) {
  const t = useT();
  const reveal = useMutation({ mutationFn: () => DiscoveryApi.contact(listingId) });
  const contact = reveal.data;

  if (!contact) {
    return (
      <View style={{ gap: spacing.sm }}>
        <Button
          title={t("external.showContact")}
          icon="call-outline"
          full
          loading={reveal.isPending}
          onPress={() => reveal.mutate()}
        />
        <Text style={{ fontSize: font.xs, color: colors.muted, textAlign: "center" }}>
          {reveal.isError ? t("external.somethingWrong") : t("external.contactHint")}
        </Text>
      </View>
    );
  }

  const nothing = contact.phones.length === 0 && !contact.email && !contact.website;

  return (
    <View style={{ gap: spacing.sm }}>
      {nothing && (
        <Text style={{ fontSize: font.sm, color: colors.muted, textAlign: "center" }}>
          {t("external.noContact")}
        </Text>
      )}

      {contact.phones.map((p) =>
        p.tel ? (
          <Button
            key={p.display}
            title={p.display}
            icon="call"
            full
            onPress={() => Linking.openURL(`tel:${p.tel}`).catch(() => undefined)}
          />
        ) : (
          // Short codes and typos exist upstream; show the text rather than a
          // button that dials nothing.
          <Text
            key={p.display}
            style={{ fontSize: font.base, fontWeight: "700", color: colors.foreground, textAlign: "center" }}
          >
            {p.display}
          </Text>
        ),
      )}

      {contact.email && (
        <Button
          title={contact.email}
          icon="mail-outline"
          variant="outline"
          full
          onPress={() => Linking.openURL(`mailto:${contact.email}`).catch(() => undefined)}
        />
      )}

      {contact.website && (
        <Button
          title={contact.website.replace(/^https?:\/\//, "")}
          icon="globe-outline"
          variant="outline"
          full
          onPress={() => Linking.openURL(contact.website!).catch(() => undefined)}
        />
      )}

      {contact.address ? (
        <Text style={{ fontSize: font.xs, color: colors.muted, textAlign: "center" }}>
          {contact.address}
        </Text>
      ) : null}
    </View>
  );
}
