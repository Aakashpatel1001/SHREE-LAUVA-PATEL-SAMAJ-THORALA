import '../models/donation_model.dart';
import '../models/event_model.dart';
import '../models/gallery_album_model.dart';
import '../models/notice_model.dart';
import '../models/samaj_info_model.dart';
import '../models/team_member_model.dart';
import '../models/transaction_model.dart';
import '../models/vadi_model.dart';

/// Gujarati-first sample data so every screen works cleanly before Firebase is connected.
/// Replace or manage these values from the Admin panel once Firebase is active.
class SampleSamajData {
  SampleSamajData._();

  static const SamajInfoModel samajInfo = SamajInfoModel(
    id: 'main',
    historyGu:
        'શ્રી લેઉવા પટેલ સમાજ થોરાળાની સ્થાપના ગામના પરિવારો વચ્ચે એકતા, '
        'પરસ્પર સહયોગ, શિક્ષણ અને સામાજિક ઉત્થાનના પવિત્ર હેતુથી કરવામાં આવી હતી. '
        'વડીલોના માર્ગદર્શન અને દાતાશ્રીઓના ઉદાર સહયોગથી સમાજે સામાજિક પ્રસંગો માટે '
        'વાડીનું નિર્માણ તેમજ વિદ્યાર્થીઓ માટે પ્રોત્સાહન કાર્યક્રમો શરૂ કર્યા.',
    historyEn:
        'Shree Lauva Patel Samaj - Thorala was founded with the noble aim of '
        'fostering unity, mutual support, education, and social upliftment among '
        'community families. Guided by elders and supported by generous donors, '
        'the Samaj built a community Vadi and started annual student welfare programs.',
    missionGu:
        '૧. સમાજના દરેક પરિવાર વચ્ચે ભાઈચારો અને એકતા મજબૂત બનાવવી.\n'
        '૨. શિક્ષણ, આરોગ્ય અને યુવા વિકાસ માટે સહાય પૂરી પાડવી.\n'
        '૩. સમાજના ફંડ, દાન અને ખર્ચમાં સંપૂર્ણ પારદર્શિતા જાળવવી.\n'
        '૪. પરંપરા, સંસ્કાર અને સેવાભાવની ભાવના આવનારી પેઢીમાં ઉજાગર કરવી.',
    missionEn:
        '1. Strengthen unity and brotherhood across every family in the Samaj.\n'
        '2. Support education, healthcare, and youth empowerment initiatives.\n'
        '3. Maintain complete transparency in all donations and expenses.\n'
        '4. Preserve cultural values and community service for future generations.',
    rulesGu:
        '• સમાજના તમામ કાર્યક્રમોમાં સમયપાલન અને શિસ્ત જાળવવી.\n'
        '• વાડી બુકિંગ સમિતિના નક્કી કરેલા નિયમો અને તારીખ મુજબ જ રહેશે.\n'
        '• દાન અને ખર્ચની દરેક નોંધ સત્તાવાર રસીદ અને હિસાબમાં રાખવામાં આવશે.\n'
        '• સામાજિક પ્રસંગોમાં વ્યસનમુક્તિ અને સ્વચ્છતાનું ખાસ પાલન કરવું.',
    rulesEn:
        '• Punctuality and discipline should be maintained at all Samaj events.\n'
        '• Vadi bookings follow committee-approved rules and availability.\n'
        '• Every donation and expense is recorded with official transparency.\n'
        '• Cleanliness and an addiction-free environment must be upheld at all functions.',
    phone: '+91 98000 00000',
    whatsapp: '+91 98000 00000',
    email: 'info@lauvasamajthorala.org',
    addressGu: 'શ્રી લેઉવા પટેલ સમાજ વાડી, થોરાળા, તા. લોધિકા, જિ. રાજકોટ, ગુજરાત',
    addressEn: 'Shree Lauva Patel Samaj Vadi, Thorala, Rajkot, Gujarat',
    timeline: <HistoryMilestone>[
      HistoryMilestone(
        year: '૧૯૮૫',
        titleGu: 'સમાજની સ્થાપના',
        titleEn: 'Foundation of Samaj',
        detailGu: 'થોરાળાના વડીલો દ્વારા સમાજ સંગઠનની પ્રથમ શરૂઆત કરવામાં આવી.',
        detailEn: 'Community elders laid the foundation of the Thorala Samaj organization.',
      ),
      HistoryMilestone(
        year: '૨૦૦૨',
        titleGu: 'સમાજ વાડીનું નિર્માણ',
        titleEn: 'Construction of Samaj Vadi',
        detailGu: 'દાતાશ્રીઓના સહયોગથી સામાજિક પ્રસંગો માટે ભવન અને વાડી તૈયાર થઈ.',
        detailEn: 'With support from donors, the community hall and Vadi were built.',
      ),
      HistoryMilestone(
        year: '૨૦૧૬',
        titleGu: 'શિક્ષણ અને સ્નેહમિલન અભિયાન',
        titleEn: 'Education & Annual Snehmilan',
        detailGu: 'દર વર્ષે તેજસ્વી વિદ્યાર્થીઓનું સન્માન અને સ્નેહમિલન શરૂ થયું.',
        detailEn: 'Started annual student felicitation and community Snehmilan gatherings.',
      ),
      HistoryMilestone(
        year: '૨૦૨૬',
        titleGu: 'ડિજિટલ સમાજ એપ',
        titleEn: 'Digital Samaj App',
        detailGu: 'સમાજની માહિતી, કાર્યક્રમો અને હિસાબની પારદર્શિતા માટે મોબાઇલ એપની શરૂઆત.',
        detailEn: 'Launched the mobile app for transparent notices, events, and accounts.',
      ),
    ],
  );

  static const List<TeamMemberModel> teamMembers = <TeamMemberModel>[
    TeamMemberModel(
      id: 't1',
      nameGu: 'શ્રી રમેશભાઈ પટેલ',
      nameEn: 'Shri Rameshbhai Patel',
      roleGu: 'પ્રમુખ',
      roleEn: 'President',
      villageGu: 'થોરાળા',
      villageEn: 'Thorala',
      phone: '+91 98000 11111',
      photoUrl: '',
      order: 1,
      isCurrent: true,
      termYear: '2024-2027',
    ),
    TeamMemberModel(
      id: 't2',
      nameGu: 'શ્રી મહેશભાઈ પટેલ',
      nameEn: 'Shri Maheshbhai Patel',
      roleGu: 'ઉપપ્રમુખ',
      roleEn: 'Vice President',
      villageGu: 'થોરાળા',
      villageEn: 'Thorala',
      phone: '+91 98000 22222',
      photoUrl: '',
      order: 2,
      isCurrent: true,
      termYear: '2024-2027',
    ),
    TeamMemberModel(
      id: 't3',
      nameGu: 'શ્રી કિશોરભાઈ પટેલ',
      nameEn: 'Shri Kishorbhai Patel',
      roleGu: 'મંત્રી',
      roleEn: 'Secretary',
      villageGu: 'થોરાળા',
      villageEn: 'Thorala',
      phone: '+91 98000 33333',
      photoUrl: '',
      order: 3,
      isCurrent: true,
      termYear: '2024-2027',
    ),
    TeamMemberModel(
      id: 't4',
      nameGu: 'શ્રી ભરતભાઈ પટેલ',
      nameEn: 'Shri Bharatbhai Patel',
      roleGu: 'ખજાનચી',
      roleEn: 'Treasurer',
      villageGu: 'થોરાળા',
      villageEn: 'Thorala',
      phone: '+91 98000 44444',
      photoUrl: '',
      order: 4,
      isCurrent: true,
      termYear: '2024-2027',
    ),
    TeamMemberModel(
      id: 't5',
      nameGu: 'શ્રી વલ્લભભાઈ પટેલ',
      nameEn: 'Shri Vallabhbhai Patel',
      roleGu: 'પૂર્વ પ્રમુખ',
      roleEn: 'Former President',
      villageGu: 'થોરાળા',
      villageEn: 'Thorala',
      phone: '+91 98000 55555',
      photoUrl: '',
      order: 1,
      isCurrent: false,
      termYear: '2021-2024',
    ),
    TeamMemberModel(
      id: 't6',
      nameGu: 'શ્રી કાનજીભાઈ પટેલ',
      nameEn: 'Shri Kanjibhai Patel',
      roleGu: 'પૂર્વ મંત્રી',
      roleEn: 'Former Secretary',
      villageGu: 'થોરાળા',
      villageEn: 'Thorala',
      phone: '+91 98000 66666',
      photoUrl: '',
      order: 2,
      isCurrent: false,
      termYear: '2021-2024',
    ),
    TeamMemberModel(
      id: 't7',
      nameGu: 'શ્રી હરિભાઈ પટેલ',
      nameEn: 'Shri Haribhai Patel',
      roleGu: 'પૂર્વ પ્રમુખ',
      roleEn: 'Former President',
      villageGu: 'થોરાળા',
      villageEn: 'Thorala',
      phone: '',
      photoUrl: '',
      order: 1,
      isCurrent: false,
      termYear: '2018-2021',
    ),
  ];

  static final List<EventModel> events = <EventModel>[
    EventModel(
      id: 'e1',
      titleGu: 'વાર્ષિક સ્નેહમિલન અને ઇનામ વિતરણ',
      titleEn: 'Annual Snehmilan & Student Felicitation',
      descriptionGu:
          'શ્રી લેઉવા પટેલ સમાજ થોરાળા દ્વારા વાર્ષિક સ્નેહમિલન, તેજસ્વી '
          'વિદ્યાર્થી સન્માન તેમજ સમૂહ ભોજન પ્રસાદનું આયોજન કરવામાં આવ્યું છે. '
          'સૌ પરિવારજનોને સમયસર પધારવા ભાવભર્યું આમંત્રણ છે.',
      descriptionEn:
          'Annual community Snehmilan, bright student felicitation ceremony, and '
          'community dinner hosted by Shree Lauva Patel Samaj - Thorala. All '
          'families are warmly invited.',
      placeGu: 'શ્રી લેઉવા પટેલ સમાજ વાડી, થોરાળા',
      placeEn: 'Shree Lauva Patel Samaj Vadi, Thorala',
      date: DateTime(2026, 12, 20),
      photoUrls: const <String>[],
      isUpcoming: true,
    ),
    EventModel(
      id: 'e2',
      titleGu: 'સમાજ આરોગ્ય અને રક્તદાન કેમ્પ',
      titleEn: 'Community Health & Blood Donation Camp',
      descriptionGu:
          'સમાજ સેવા ટ્રસ્ટના સહયોગથી મફત આરોગ્ય તપાસ અને રક્તદાન કેમ્પનું '
          'આયોજન કરવામાં આવશે. યુવાનોને વધુમાં વધુ જોડાવા અનુરોધ છે.',
      descriptionEn:
          'Free health check-up and blood donation camp organized in '
          'collaboration with local doctors. Youth members are encouraged to participate.',
      placeGu: 'સમાજ ભવન પ્રાંગણ, થોરાળા',
      placeEn: 'Samaj Bhavan Campus, Thorala',
      date: DateTime(2027, 1, 12),
      photoUrls: const <String>[],
      isUpcoming: true,
    ),
    EventModel(
      id: 'e3',
      titleGu: 'શરદ પૂનમ રાસ-ગરબા મહોત્સવ',
      titleEn: 'Sharad Purnima Ras-Garba Festival',
      descriptionGu:
          'ગત વર્ષે સમાજના પરિવારો અને યુવાનોની ઉત્સાહભરી હાજરીમાં ભવ્ય '
          'રાસ-ગરબા અને પ્રસાદનો કાર્યક્રમ સફળતાપૂર્વક સંપન્ન થયો.',
      descriptionEn:
          'Traditional Ras-Garba celebration and community prasad held with '
          'enthusiastic participation from families and youth.',
      placeGu: 'સમાજ વાડી, થોરાળા',
      placeEn: 'Samaj Vadi, Thorala',
      date: DateTime(2026, 10, 25),
      photoUrls: const <String>[],
      isUpcoming: false,
    ),
  ];

  static const List<GalleryAlbumModel> galleryAlbums = <GalleryAlbumModel>[
    GalleryAlbumModel(
      id: 'g1',
      albumTitleGu: 'સમાજ વાડી પ્રાંગણ અને ભવન',
      albumTitleEn: 'Samaj Vadi Campus & Hall',
      coverUrl: '',
      imageUrls: <String>[],
    ),
    GalleryAlbumModel(
      id: 'g2',
      albumTitleGu: 'વાર્ષિક સ્નેહમિલન અને ઇનામ વિતરણ',
      albumTitleEn: 'Annual Snehmilan & Felicitation',
      coverUrl: '',
      imageUrls: <String>[],
    ),
    GalleryAlbumModel(
      id: 'g3',
      albumTitleGu: 'શરદ પૂનમ રાસ-ગરબા મહોત્સવ',
      albumTitleEn: 'Sharad Purnima Ras-Garba',
      coverUrl: '',
      imageUrls: <String>[],
    ),
    GalleryAlbumModel(
      id: 'g4',
      albumTitleGu: 'રક્તદાન અને આરોગ્ય શિબિર',
      albumTitleEn: 'Blood Donation & Health Camp',
      coverUrl: '',
      imageUrls: <String>[],
    ),
  ];

  static const VadiModel vadiInfo = VadiModel(
    id: 'main',
    descriptionGu:
        'શ્રી લેઉવા પટેલ સમાજ વાડી - થોરાળા લગ્ન, સગાઈ, ધાર્મિક પ્રસંગો અને '
        'સામાજિક મીટિંગ માટે વિશાળ હોલ, રસોડું, રૂમ અને પાર્કિંગની સુવિધા ધરાવે છે.',
    descriptionEn:
        'Shree Lauva Patel Samaj Vadi - Thorala offers a spacious hall, kitchen, '
        'guest rooms, and parking facilities for weddings, engagements, and community functions.',
    addressGu: 'શ્રી લેઉવા પટેલ સમાજ વાડી, થોરાળા, તા. લોધિકા, જિ. રાજકોટ, ગુજરાત',
    addressEn: 'Shree Lauva Patel Samaj Vadi, Thorala, Lodhika, Rajkot, Gujarat',
    mapLink: 'https://maps.google.com/?q=Thorala+Rajkot+Gujarat',
    rulesGu:
        '• વાડી બુકિંગ ઓછામાં ઓછા ૧૫ દિવસ અગાઉ સમિતિ પાસે કરાવવું.\n'
        '• પ્રસંગ પૂર્ણ થયા બાદ હોલ અને રસોડાની સ્વચ્છતા જાળવવી.\n'
        '• વાડી પરિસરમાં કોઈપણ પ્રકારના વ્યસન કે ફટાકડા પર પ્રતિબંધ રહેશે.\n'
        '• લાઇટ, પાણી અને ફર્નિચરનો કાળજીપૂર્વક ઉપયોગ કરવો.',
    rulesEn:
        '• Book the Vadi with the committee at least 15 days in advance.\n'
        '• Maintain cleanliness in the hall and kitchen after the event.\n'
        '• Tobacco, alcohol, and firecrackers are strictly prohibited on campus.\n'
        '• Please handle electricity, water, and furniture responsibly.',
    chargesGu:
        '• સમાજના સભ્યો (લગ્ન પ્રસંગ): ₹૧૫,૦૦૦ / દિવસ\n'
        '• નાનો સામાજિક / ધાર્મિક પ્રસંગ: ₹૫,૦૦૦ / દિવસ\n'
        '• સફાઈ તથા લાઇટ બિલ નિયમ મુજબ અલગ રહેશે.',
    chargesEn:
        '• Samaj Members (Wedding): ₹15,000 / day\n'
        '• Small Social / Religious Function: ₹5,000 / day\n'
        '• Cleaning & electricity charges apply as per committee rules.',
    photoUrls: <String>[],
    contactNameGu: 'શ્રી કિશોરભાઈ પટેલ (વાડી વ્યવસ્થાપક)',
    contactNameEn: 'Shri Kishorbhai Patel (Vadi Manager)',
    contactPhone: '+91 98000 33333',
  );

  static final List<DonationModel> donations = <DonationModel>[
    DonationModel(
      id: 'd1',
      donorNameGu: 'શ્રી રમેશભાઈ પટેલ પરિવાર',
      donorNameEn: 'Shri Rameshbhai Patel Family',
      purposeGu: 'સમાજ વાડી વિકાસ ફંડ',
      purposeEn: 'Samaj Vadi Development Fund',
      amount: 51000,
      date: DateTime(2026, 11, 10),
    ),
    DonationModel(
      id: 'd2',
      donorNameGu: 'શ્રી મહેશભાઈ ગોવિંદભાઈ પટેલ',
      donorNameEn: 'Shri Maheshbhai Govindbhai Patel',
      purposeGu: 'શિક્ષણ અને ઇનામ વિતરણ ફંડ',
      purposeEn: 'Education & Scholarship Fund',
      amount: 25000,
      date: DateTime(2026, 9, 18),
    ),
    DonationModel(
      id: 'd3',
      donorNameGu: 'શ્રી નરેશભાઈ રામજીભાઈ પટેલ',
      donorNameEn: 'Shri Nareshbhai Ramjibhai Patel',
      purposeGu: 'વાર્ષિક સ્નેહમિલન ભોજન પ્રસાદ',
      purposeEn: 'Annual Snehmilan Prasad',
      amount: 15000,
      date: DateTime(2026, 6, 5),
    ),
    DonationModel(
      id: 'd4',
      donorNameGu: 'શ્રી વલ્લભભાઈ મોહનભાઈ પટેલ',
      donorNameEn: 'Shri Vallabhbhai Mohanbhai Patel',
      purposeGu: 'સમાજ ભવન રસોડા સાધન સહાય',
      purposeEn: 'Samaj Hall Kitchen Equipment',
      amount: 21000,
      date: DateTime(2025, 12, 12),
    ),
    DonationModel(
      id: 'd5',
      donorNameGu: 'શ્રી પરેશભાઈ જયંતિભાઈ પટેલ',
      donorNameEn: 'Shri Pareshbhai Jayantibhai Patel',
      purposeGu: 'આરોગ્ય અને રક્તદાન કેમ્પ',
      purposeEn: 'Health & Blood Donation Camp',
      amount: 11000,
      date: DateTime(2025, 8, 22),
    ),
  ];

  static final List<TransactionModel> transactions = <TransactionModel>[
    TransactionModel(
      id: 'tx1',
      type: 'income',
      amount: 51000,
      date: DateTime(2026, 11, 10),
      categoryGu: 'વાડી વિકાસ દાન',
      categoryEn: 'Vadi Development Donation',
      noteGu: 'દાતાશ્રી તરફથી વાડી વિકાસ માટે મળેલ રકમ',
      noteEn: 'Contribution received for Vadi development',
    ),
    TransactionModel(
      id: 'tx2',
      type: 'income',
      amount: 30000,
      date: DateTime(2026, 11, 18),
      categoryGu: 'વાડી ભાડું આવક',
      categoryEn: 'Vadi Booking Rent',
      noteGu: 'લગ્ન પ્રસંગ વાડી બુકિંગ ભાડું (૨ દિવસ)',
      noteEn: 'Wedding hall booking rent (2 days)',
    ),
    TransactionModel(
      id: 'tx3',
      type: 'expense',
      amount: 18500,
      date: DateTime(2026, 11, 22),
      categoryGu: 'વાડી મરામત અને લાઇટ બિલ',
      categoryEn: 'Vadi Maintenance & Electricity',
      noteGu: 'હોલ પંખા, લાઇટિંગ અને પાણી મોટર રીપેરીંગ',
      noteEn: 'Hall fans, lighting, and water pump maintenance',
    ),
    TransactionModel(
      id: 'tx4',
      type: 'income',
      amount: 25000,
      date: DateTime(2026, 10, 15),
      categoryGu: 'શિક્ષણ ફંડ દાન',
      categoryEn: 'Education Fund',
      noteGu: 'તેજસ્વી વિદ્યાર્થી ઇનામ વિતરણ માટે દાન',
      noteEn: 'Donation for student scholarship awards',
    ),
    TransactionModel(
      id: 'tx5',
      type: 'expense',
      amount: 14200,
      date: DateTime(2026, 10, 26),
      categoryGu: 'શરદ પૂનમ પ્રસાદ અને સાઉન્ડ',
      categoryEn: 'Sharad Purnima Event Expense',
      noteGu: 'ગરબા મહોત્સવ સાઉન્ડ, લાઇટ અને પ્રસાદ ખર્ચ',
      noteEn: 'Sound, lighting, and prasad expenses',
    ),
    TransactionModel(
      id: 'tx6',
      type: 'income',
      amount: 32000,
      date: DateTime(2025, 12, 12),
      categoryGu: 'વાર્ષિક ફાળો અને દાન',
      categoryEn: 'Annual Contribution',
      noteGu: 'ડિસેમ્બર ૨૦૨૫ સમાજ ફાળો',
      noteEn: 'December 2025 community contribution',
    ),
    TransactionModel(
      id: 'tx7',
      type: 'expense',
      amount: 16000,
      date: DateTime(2025, 12, 20),
      categoryGu: 'સફાઈ અને રસોડા સાધન ખર્ચ',
      categoryEn: 'Cleaning & Kitchen Supplies',
      noteGu: 'વાડી રસોડા વાસણ અને સ્વચ્છતા ખર્ચ',
      noteEn: 'Vadi kitchen utensils and cleaning costs',
    ),
  ];

  static final List<NoticeModel> notices = <NoticeModel>[
    NoticeModel(
      id: 'n1',
      titleGu: 'વાર્ષિક સ્નેહમિલન અને વિદ્યાર્થી સન્માન સૂચના',
      titleEn: 'Annual Snehmilan & Student Felicitation Notice',
      bodyGu:
          'થોરાળા સમાજ વાડી ખાતે આગામી વાર્ષિક સ્નેહમિલન અને તેજસ્વી વિદ્યાર્થીઓનું '
          'ઇનામ વિતરણ યોજાશે. ધોરણ ૧૦ અને ૧૨ ના વિદ્યાર્થીઓએ પોતાના માર્કશીટની '
          'નકલ સમિતિના મંત્રીશ્રી પાસે જમા કરાવવી.',
      bodyEn:
          'The Annual Snehmilan and Student Felicitation ceremony will be held at '
          'Thorala Samaj Vadi. Class 10 & 12 students are requested to submit a '
          'copy of their marksheet to the committee secretary.',
      date: DateTime(2026, 11, 28),
    ),
    NoticeModel(
      id: 'n2',
      titleGu: 'સમાજ વાડી સ્વચ્છતા અને બુકિંગ નિયમો',
      titleEn: 'Samaj Vadi Cleanliness & Booking Rules',
      bodyGu:
          'દરેક કૌટુંબિક પ્રસંગ બાદ વાડી પરિસર સ્વચ્છ રાખવા અને ઓછામાં ઓછા '
          '૧૫ દિવસ પહેલાં બુકિંગ નોંધાવવા સૌ સભ્યોને નમ્ર વિનંતી છે.',
      bodyEn:
          'Members are requested to keep the Vadi campus clean after family '
          'functions and confirm bookings at least 15 days in advance.',
      date: DateTime(2026, 11, 15),
    ),
    NoticeModel(
      id: 'n3',
      titleGu: 'માસિક દાન અને ખર્ચ હિસાબ પારદર્શિતા',
      titleEn: 'Monthly Accounts Transparency Update',
      bodyGu:
          'સમાજના તમામ દાન, આવક અને ખર્ચના હિસાબ દર મહિને એપમાં અપડેટ કરવામાં '
          'આવે છે જેથી દરેક સભ્ય સરળતાથી માહિતી જોઈ શકે.',
      bodyEn:
          'All community donations, income, and expense records are updated '
          'monthly in the app for complete member transparency.',
      date: DateTime(2026, 11, 1),
    ),
  ];
}
