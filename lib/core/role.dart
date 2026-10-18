// One role per account (KISS, 18 Oct 2026): Fermer, Traktor sahibi or Sürücü.
// The server keeps four account flags; the app reads them as one role, the
// same way the web does.

import '../data/models.g.dart';

/// MARKET (disabled): the marketplace is off while Fermachi is tractor
/// sharing. Seller-only screens and fields check this.
const kMarketEnabled = false;

enum AppRole { farmer, owner, driver }

/// Owner if they have tractors, else driver if they drive, else farmer
/// (a former seller-only account reads as a farmer).
AppRole roleOf(User? u) {
  if (u?.isTractorOwner ?? false) return AppRole.owner;
  if (u?.isOperator ?? false) return AppRole.driver;
  return AppRole.farmer;
}

/// The one profile update that makes [role] the account's role. An owner
/// keeps their driver side (an owner who drives has both).
Map<String, Object?> roleBody(AppRole role) => switch (role) {
      AppRole.farmer => {'is_farmer': true, 'is_seller': false, 'is_tractor_owner': false, 'is_operator': false},
      AppRole.owner => {'is_tractor_owner': true, 'is_farmer': false, 'is_seller': false},
      AppRole.driver => {'is_operator': true, 'is_tractor_owner': false, 'is_farmer': false, 'is_seller': false},
    };

/// The setup status of the role's side: approved, pending, rejected or none
/// (a farmer is always ready).
String roleStatus(User? u) => switch (roleOf(u)) {
      AppRole.farmer => 'approved',
      AppRole.owner => u?.ownerStatus ?? 'none',
      AppRole.driver => u?.operatorStatus ?? 'none',
    };

/// What a new owner said at sign-up ("Traktoru özün sürürsən?"), the owner
/// form's starting answer.
bool? ownerDrivesSelfHint;
