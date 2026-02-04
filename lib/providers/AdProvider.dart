import 'dart:developer';
import 'package:anand_ms_main/screens/services/adHelper.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdProvider extends ChangeNotifier {
  bool isHomePageBannerLoaded = false;
  late BannerAd homePageBanner;

  bool isDetailsPageBannerLoaded = false;
  late BannerAd detailsPageBanner;

  bool isHeadPageBannerLoaded = false;
  late BannerAd headPageBanner;

  bool isFamilyPageBannerLoaded = false;
  late BannerAd familyPageBanner;

  bool isCommitteePageLoaded = false;
  late BannerAd committeePageBanner;

  bool isFamilyFullPageAdLoaded = false;
  late InterstitialAd familyFullPageAd;


//Home Page Banner
  void initializeHomePageBanner() async {
    homePageBanner = BannerAd(
      size: AdSize.banner,
      adUnitId: AdHelper.homePageBanner(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          isHomePageBannerLoaded = true;
          notifyListeners(); 
        },
        onAdClosed: (ad) {
          ad.dispose();
          isHomePageBannerLoaded = false;
          notifyListeners(); 
        },
        onAdFailedToLoad: (ad, err) {
          log(err.toString());
          isHomePageBannerLoaded = false;
          notifyListeners(); 
        },
      ),
      request: const AdRequest(),
    );

    await homePageBanner.load();
  }

//Head name Page Banner
  void initializeHeadPageBanner() async {
    headPageBanner = BannerAd(
      size: AdSize.banner,
      adUnitId: AdHelper.headPageBanner(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          isHeadPageBannerLoaded = true;
          notifyListeners(); 
        },
        onAdClosed: (ad) {
          ad.dispose();
          isHeadPageBannerLoaded = false;
          notifyListeners(); 
        },
        onAdFailedToLoad: (ad, err) {
          log(err.toString());
          isHeadPageBannerLoaded = false;
          notifyListeners(); 
        },
      ),
      request: const AdRequest(),
    );

    await headPageBanner.load();
  }

//Details Page Banner
  void initializeDetailsPageBanner() async {
    detailsPageBanner = BannerAd(
      size: AdSize.banner,
      adUnitId: AdHelper.detailsPageBanner(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          isDetailsPageBannerLoaded = true;
          notifyListeners(); 
        },
        onAdClosed: (ad) {
          ad.dispose();
          isDetailsPageBannerLoaded = false;
          notifyListeners(); 
        },
        onAdFailedToLoad: (ad, err) {
          log(err.toString());
          isDetailsPageBannerLoaded = false;
          notifyListeners(); 
        },
      ),
      request: const AdRequest(),
    );

    await detailsPageBanner.load();
  }

//Family Page Banner
  void initializeFamilyPageBanner() async {
    familyPageBanner = BannerAd(
      size: AdSize.banner,
      adUnitId: AdHelper.familyPageBanner(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          isFamilyPageBannerLoaded = true;
          notifyListeners(); 
        },
        onAdClosed: (ad) {
          ad.dispose();
          isFamilyPageBannerLoaded = false;
          notifyListeners(); 
        },
        onAdFailedToLoad: (ad, err) {
          log(err.toString());
          isFamilyPageBannerLoaded = false;
          notifyListeners(); 
        },
      ),
      request: const AdRequest(),
    );

    await familyPageBanner.load();
  }

//Committee Page Banner
  void initializeCommitteePageBanner() async {
    committeePageBanner = BannerAd(
      size: AdSize.banner,
      adUnitId: AdHelper.committeePageBanner(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          isCommitteePageLoaded = true;
          notifyListeners(); 
        },
        onAdClosed: (ad) {
          ad.dispose();
          isCommitteePageLoaded = false;
          notifyListeners();
        },
        onAdFailedToLoad: (ad, err) {
          log(err.toString());
          isCommitteePageLoaded = false;
          notifyListeners(); 
        },
      ),
      request: const AdRequest(),
    );

    await committeePageBanner.load();
  }


//Full Page Banner
  void initializeFamilyFullPageAd() async {
    await InterstitialAd.load(
      adUnitId: AdHelper.familyFullPageAd(),
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          familyFullPageAd = ad;
          isFamilyFullPageAdLoaded = true;
          notifyListeners(); 
        },
        onAdFailedToLoad: (err) {
          log(err.toString());
          isFamilyFullPageAdLoaded = false;
          notifyListeners(); 
        },
      ),
    );
  }

  @override
  void dispose() {
    homePageBanner.dispose();
    detailsPageBanner.dispose();
    familyFullPageAd.dispose();
    super.dispose();
  }
}
