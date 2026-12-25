/// What the app says about privacy. Google Play wants this inside the app as well as on a web page,
/// so after a change here, also change https://qr.abhishek-sharma.com.np/privacy, which is
/// `privacy.html` in the repository of the website.
const privacyPolicy = <({String title, String text})>[
  (
    title: 'Nothing is collected',
    text:
        'QR Stamp has no account, no ads and no tracking. It cannot use the internet by itself, so '
        'nothing you make or type is sent to anyone.',
  ),
  (
    title: 'Your pictures stay here',
    text:
        'The app only sees the pictures you choose. It keeps a copy of your last few inside the '
        'app, until you remove them or the app. They are left out of cloud backups.',
  ),
  (
    title: 'You decide what leaves',
    text:
        'A stamp is only saved or copied when you press the button for it. New versions come from '
        'Google Play, under its own privacy policy.',
  ),
];
