import 'dart:io';

class AdHelper {
  static bool isTestMode = true;

//Home Page
  static String homePageBanner() {
    if (Platform.isAndroid) {
      return isTestMode
          ? "ca-app-pub-3940256099942544/6300978111"
          : "ca-app-pub-6928910221474763/3617106606";
    } else if (Platform.isIOS) {
      return isTestMode
          ? "ca-app-pub-3940256099942544/2934735716"
          : ""; // Use actual iOS ad unit ID
    } else {
      return "";
    }
  }

//Head Name Page
  static String headPageBanner() {
    if (Platform.isAndroid) {
      return isTestMode
          ? "ca-app-pub-3940256099942544/6300978111"
          : "ca-app-pub-6928910221474763/1598253827";
    } else if (Platform.isIOS) {
      return isTestMode
          ? "ca-app-pub-3940256099942544/2934735716"
          : ""; // Use actual iOS ad unit ID
    } else {
      return "";
    }
  }

//Personal Detail page
  static String detailsPageBanner() {
    if (Platform.isAndroid) {
      return isTestMode
          ? "ca-app-pub-3940256099942544/6300978111"
          : "ca-app-pub-6928910221474763/6882370091";
    } else if (Platform.isIOS) {
      return isTestMode
          ? "ca-app-pub-3940256099942544/2934735716"
          : ""; // Use actual iOS ad unit ID
    } else {
      return "";
    }
  }

//family Detail page
  static String familyPageBanner() {
    if (Platform.isAndroid) {
      return isTestMode
          ? "ca-app-pub-3940256099942544/6300978111"
          : "ca-app-pub-6928910221474763/1426057537";
    } else if (Platform.isIOS) {
      return isTestMode
          ? "ca-app-pub-3940256099942544/2934735716"
          : ""; // Use actual iOS ad unit ID
    } else {
      return "";
    }
  }

//Committee Page
  static String committeePageBanner() {
    if (Platform.isAndroid) {
      return isTestMode
          ? "ca-app-pub-3940256099942544/6300978111"
          : "ca-app-pub-6928910221474763/4032845470";
    } else if (Platform.isIOS) {
      return isTestMode
          ? "ca-app-pub-3940256099942544/2934735716"
          : ""; // Use actual iOS ad unit ID
    } else {
      return "";
    }
  }

//Full Banner
  static String familyFullPageAd() {
    if (Platform.isAndroid) {
      return isTestMode
          ? "ca-app-pub-3940256099942544/1033173712"
          : "ca-app-pub-6928910221474763/4256206750";
    } else if (Platform.isIOS) {
      return isTestMode
          ? "ca-app-pub-3940256099942544/4411468910"
          : ""; // Use actual iOS ad unit ID
    } else {
      return "";
    }
  }
}
