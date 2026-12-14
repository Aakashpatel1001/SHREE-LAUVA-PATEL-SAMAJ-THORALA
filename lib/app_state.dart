import 'package:flutter/foundation.dart';

import 'community_data.dart';

late final CommunityRepository communityRepository;
final ValueNotifier<bool> useEnglish = ValueNotifier<bool>(false);

String tr(String gujarati, String english) =>
    useEnglish.value ? english : gujarati;
