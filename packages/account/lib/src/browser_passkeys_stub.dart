import 'device_passkeys.dart';

/// The browser's passkeys: there is none here.
DevicePasskeys browserPasskeys() => throw UnsupportedError('no browser');
