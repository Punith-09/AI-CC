import 'package:flutter_test/flutter_test.dart';

import '../../../../../lib/features/artist_profile/data/models/artist_model.dart';

void main() {
  test('does not infer profile verification from a plan', () {
    final artist = ArtistModel.fromJson({'plan': 'pro'});

    expect(artist.plan, 'pro');
    expect(artist.isVerified, isFalse);
  });

  test('preserves verification flags returned by the profile API', () {
    final topLevelFlag = ArtistModel.fromJson({'isVerified': true});
    final detailsFlag = ArtistModel.fromJson({
      'details': {'verified': true},
    });

    expect(topLevelFlag.isVerified, isTrue);
    expect(detailsFlag.isVerified, isTrue);
  });
}
