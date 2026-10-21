// One role per account (KISS, 18 Oct 2026). Since 21 Oct 2026 owner and
// driver are one in-app role, Traktor sahibi: sign-up still asks Fermer,
// Traktor sahibi or Sürücü (kept as data), but the app shows two views. The
// server keeps four account flags; the app reads them as one role, the same
// way the web does.

import '../data/models.g.dart';

/// MARKET (disabled): the marketplace is off while Fermachi is tractor
/// sharing. Seller-only screens and fields check this.
const kMarketEnabled = false;

enum AppRole { farmer, owner, driver }

/// The tractor side (an owner, or a driver from sign-up) reads as owner;
/// everyone else as farmer (a former seller-only account too). [AppRole.driver]
/// is only the sign-up choice.
AppRole roleOf(User? u) {
  if ((u?.isTractorOwner ?? false) || (u?.isOperator ?? false)) return AppRole.owner;
  return AppRole.farmer;
}

/// The one profile update that makes [role] the account's role. An owner
/// keeps their driver side (an owner who drives has both).
Map<String, Object?> roleBody(AppRole role) => switch (role) {
      AppRole.farmer => {'is_farmer': true, 'is_seller': false, 'is_tractor_owner': false, 'is_operator': false},
      AppRole.owner => {'is_tractor_owner': true, 'is_farmer': false, 'is_seller': false},
      AppRole.driver => {'is_operator': true, 'is_tractor_owner': false, 'is_farmer': false, 'is_seller': false},
    };

/// The setup status of the tractor side: approved when either form (owner
/// or driver) is approved, else pending, rejected or none (a farmer is
/// always ready).
String roleStatus(User? u) {
  if (roleOf(u) == AppRole.farmer) return 'approved';
  final s = [u?.ownerStatus ?? 'none', u?.operatorStatus ?? 'none'];
  for (final want in const ['approved', 'pending', 'rejected']) {
    if (s.contains(want)) return want;
  }
  return 'none';
}

/// What a new owner said at sign-up ("Traktoru özün sürürsən?"), the owner
/// form's starting answer.
bool? ownerDrivesSelfHint;
