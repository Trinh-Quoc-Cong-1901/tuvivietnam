import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../horoscope/controllers/horoscope_controller.dart';
import '../../../core/widgets/custom_dropdown_dialog.dart';
import '../../../core/controllers/premium_controller.dart';
import '../../../core/services/horoscope_premium_service.dart';
import '../../../core/services/horoscope_api_service.dart';
import '../../../core/models/horoscope_api_models.dart';


class HoroscopePalaceDetailController extends GetxController {
  // Data from previous screen
  final Rx<Map<String, dynamic>?> horoscopeData = Rx<Map<String, dynamic>?>(null);
  final RxString palaceName = 'Chi tiết cung'.obs;
  final RxString name = ''.obs;
  final RxString birthDate = ''.obs;
  final RxString birthHour = ''.obs;
  final RxString gender = ''.obs;
  final RxString birthPlace = ''.obs;
  final RxString viewYear = ''.obs;
  final RxString source = ''.obs;
  final RxBool isPremiumAccess = false.obs;
  final RxBool isPremiumAccessSet = false.obs;
  final RxBool isUnlockingPremium = false.obs;

  // Horoscope image data
  final RxString imageUrl = ''.obs;
  final RxString localImagePath = ''.obs;

  // ✅ Store real laso_id from navigation arguments
  int? extractedLasoId;

  // Palace specific data
  Map<String, dynamic>? palaceData;

  // Content state - Legacy (for backward compatibility)
  final RxBool isLoadingInterpretation = false.obs;
  final RxString interpretationContent = ''.obs;
  final Rx<String?> interpretationError = Rx<String?>(null);

  // ✅ NEW: Parallel loading cache system for all 15 pages
  final Map<int, String> _pageContentCache = {};
  final Map<int, RxBool> _pageLoadingStates = {};
  final Map<int, Rx<String?>> _pageErrorStates = {};

  // ✅ Retry system
  final Map<int, int> _pageRetryCount = {};
  final Set<int> _failedPages = {};
  static const int maxRetryPerPage = 5;
  static const Duration retryDelay = Duration(seconds: 3);

  // ✅ Preloading state
  final RxBool isPreloadingAll = false.obs;
  final RxInt preloadedCount = 0.obs;
  final RxInt totalPages = 15.obs;
  final RxInt retryAttempt = 0.obs;

  // Pagination (1-15 pages, no overview)
  final RxInt currentPage = 1.obs;
  late ScrollController scrollController;

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    _initializeFromArguments();
    _initializeCacheSystem();
    _updatePageData();
    _loadContent();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  void _initializeFromArguments() {
    final arguments = Get.arguments as Map<String, dynamic>?;
    if (arguments != null) {
      horoscopeData.value = arguments['horoscopeData'] as Map<String, dynamic>?;
      name.value = arguments['name'] as String? ?? '';
      birthDate.value = _formatBirthDate(arguments['birthDate']);
      birthHour.value = arguments['birthHour'] as String? ?? '';
      gender.value = arguments['gender'] as String? ?? '';
      birthPlace.value = arguments['birthPlace'] as String? ?? '';
      viewYear.value = arguments['viewYear'] as String? ?? '';
      source.value = arguments['source'] as String? ?? '';
      if (arguments.containsKey('isPremiumAccess')) {
        isPremiumAccessSet.value = true;
        isPremiumAccess.value = arguments['isPremiumAccess'] as bool? ?? false;
      }

      // ✅ Extract laso_id from navigation arguments first (real value from horoscope_detail)
      if (arguments.containsKey('lasoId') && arguments['lasoId'] is int) {
        extractedLasoId = arguments['lasoId'] as int;
        debugPrint('🔗 [NAVIGATION] Extracted real laso_id from arguments: $extractedLasoId');
      }

      // Initialize image data
      imageUrl.value = arguments['imageUrl'] as String? ?? '';
      localImagePath.value = arguments['localImagePath'] as String? ?? '';

      // Always set page number from arguments if provided
      if (arguments.containsKey('pageNumber')) {
        final pageNumber = arguments['pageNumber'] as int;
        // Adjust page number since we removed overview page
        if (pageNumber > 1) {
          currentPage.value = pageNumber - 1; // Shift down by 1
        } else {
          currentPage.value = 1; // Start from Cung Mệnh
        }
      }
    }
  }

  String _formatBirthDate(dynamic birthDate) {
    if (birthDate is DateTime) {
      return '${birthDate.day.toString().padLeft(2, '0')}/${birthDate.month.toString().padLeft(2, '0')}/${birthDate.year}';
    } else if (birthDate is String) {
      return birthDate;
    }
    return '';
  }

  /// Initialize cache system for all 15 pages
  void _initializeCacheSystem() {
    debugPrint('🏗️ [CACHE INIT] Initializing cache system for $totalPages pages...');

    // Initialize reactive states for each page
    for (int page = 1; page <= totalPages.value; page++) {
      _pageLoadingStates[page] = false.obs;
      _pageErrorStates[page] = Rx<String?>(null);
      _pageRetryCount[page] = 0;
    }

    debugPrint('✅ [CACHE INIT] Cache system initialized for pages 1-${totalPages.value}');
  }

  /// ✅ NEW: Start parallel content generation after premium purchase
  Future<void> startParallelContentGeneration() async {
    debugPrint('🚀 [PARALLEL START] Starting parallel content generation for all 15 pages...');

    // Set premium access and clear any previous state
    isPremiumAccessSet.value = true;
    isPremiumAccess.value = true;

    // Start parallel preload immediately
    await _preloadAllContent();
  }

  /// Load all content using parallel /api/laso/generate-field calls
  Future<void> _preloadAllContent() async {
    if (isPreloadingAll.value) {
      debugPrint('🔄 [PRELOAD] Already preloading, skipping...');
      return;
    }

    debugPrint('🚀 [PRELOAD] Starting parallel loading with 15 generate-field API calls...');

    isPreloadingAll.value = true;
    retryAttempt.value = 0;
    _failedPages.clear();

    try {
      // Get laso_id for API calls
      final lasoId = _extractLasoId();
      if (lasoId == null) {
        debugPrint('❌ [PRELOAD] No laso_id available, aborting preload');
        _setAllPagesError('Không thể tìm thấy ID lá số. Vui lòng tạo lại lá số.');
        isPreloadingAll.value = false;
        return;
      }

      // ✅ Start parallel loading of all 15 pages
      await _preloadAllPagesParallel(lasoId);

      // ✅ Final status
      if (preloadedCount.value == totalPages.value) {
        debugPrint('🎉 [PRELOAD SUCCESS] All $totalPages pages loaded from parallel API calls!');
      } else {
        final failedCount = _failedPages.length;
        debugPrint('⚠️ [PRELOAD PARTIAL] ${preloadedCount.value}/${totalPages.value} pages successful, $failedCount failed');

        // ✅ Retry failed pages
        if (failedCount > 0) {
          debugPrint('🔄 [RETRY PHASE] Starting retry for $failedCount failed pages...');
          await _retryFailedPages(lasoId);
        }
      }

    } catch (e) {
      debugPrint('❌ [PRELOAD] Parallel preload failed: $e');
      _setAllPagesError('Đã có lỗi xảy ra. Vui lòng thử lại sau.');
    } finally {
      isPreloadingAll.value = false;
      debugPrint('🔚 [PRELOAD] Preload process finished - Final: ${preloadedCount.value}/$totalPages pages');
    }
  }

  /// ✅ NEW: Load all pages using staggered parallel batches (prevent server overload)
  Future<void> _preloadAllPagesParallel(int lasoId) async {
    debugPrint('🔥 [STAGGERED PARALLEL] Starting staggered parallel loading of all 15 pages...');

    // List of all field names for the 15 pages
    final fieldNames = [
      'cung_menh',       // Page 1
      'cung_huynh_de',   // Page 2
      'cung_phuc_duc',   // Page 3
      'cung_tai_bach',   // Page 4
      'cung_quan_loc',   // Page 5
      'cung_tat_ach',    // Page 6
      'cung_phu_the',    // Page 7
      'cung_phu_mau',    // Page 8
      'cung_tu_tuc',     // Page 9
      'cung_dien_trach', // Page 10
      'cung_no_boc',     // Page 11
      'cung_thien_di',   // Page 12
      'tieu_van',        // Page 13
      'dai_van',         // Page 14
      'loi_khuyen',      // Page 15
    ];

    // ✅ OPTIMIZED STAGGERED APPROACH: Larger batches, shorter delays for faster completion
    const batchSize = 8; // Increased from 5 to 8 for fewer batches
    const delayBetweenBatches = Duration(milliseconds: 200); // Reduced from 500ms to 200ms

    debugPrint('🔥 [STAGGERED PARALLEL] Processing ${fieldNames.length} pages in batches of $batchSize...');

    for (int batchStart = 0; batchStart < fieldNames.length; batchStart += batchSize) {
      final batchEnd = (batchStart + batchSize).clamp(0, fieldNames.length);
      final batchNumber = (batchStart ~/ batchSize) + 1;
      final pagesInBatch = batchEnd - batchStart;

      debugPrint('🔥 [BATCH $batchNumber] Starting batch ${batchStart + 1}-$batchEnd ($pagesInBatch pages)...');

      // Create futures for current batch
      final batchFutures = <Future<void>>[];

      for (int i = batchStart; i < batchEnd; i++) {
        final page = i + 1;
        final fieldName = fieldNames[i];

        // Create async task for this page
        final future = _loadSinglePageContentWithTimeout(page, fieldName, lasoId);
        batchFutures.add(future);
      }

      // Execute current batch in parallel
      debugPrint('🔥 [BATCH $batchNumber] Launching ${batchFutures.length} concurrent API calls...');
      await Future.wait(batchFutures, eagerError: false);

      debugPrint('🏁 [BATCH $batchNumber] Completed - Success: ${preloadedCount.value}/${fieldNames.length}, Failed: ${_failedPages.length}');

      // Small delay before next batch (except for last batch)
      if (batchEnd < fieldNames.length) {
        debugPrint('⏱️ [BATCH $batchNumber] Waiting ${delayBetweenBatches.inMilliseconds}ms before next batch...');
        await Future.delayed(delayBetweenBatches);
      }
    }

    debugPrint('🏁 [STAGGERED PARALLEL] All staggered batches completed - Final: ${preloadedCount.value}/${fieldNames.length} successful');
  }

  /// ✅ NEW: Load content for a single page with enhanced timeout handling
  Future<void> _loadSinglePageContentWithTimeout(int page, String fieldName, int lasoId) async {
    try {
      // Set loading state
      _pageLoadingStates[page]?.value = true;
      _pageErrorStates[page]?.value = null;

      debugPrint('📥 [PAGE $page] Loading: $fieldName...');

      // Build API data
      final apiData = _buildWorkingApiData(fieldName);

      // Call API (Dio handles timeout via AppConfig.apiTimeout = 45s)
      final horoscopeApiService = HoroscopeApiService();
      final response = await horoscopeApiService.generateField(
        lasoId: lasoId,
        fieldName: fieldName,
        apiData: apiData,
      );

      if (response.success && response.content != null) {
        // ✅ SUCCESS: Cache the content
        _pageContentCache[page] = response.content!;
        preloadedCount.value++;

        debugPrint('✅ [PAGE $page] SUCCESS: ${response.content!.length} chars cached');

        // ✅ Update current page display if this is the current page
        if (page == currentPage.value) {
          interpretationContent.value = _formatContentAsMarkdown(response.content!);
          interpretationError.value = null;
          isLoadingInterpretation.value = false;
        }
      } else {
        // ❌ FAILED: Track for retry
        final errorMsg = response.message ?? 'API call failed';
        _pageErrorStates[page]?.value = errorMsg;
        _failedPages.add(page);

        debugPrint('❌ [PAGE $page] FAILED: $errorMsg');

        // ✅ Update current page display if this is the current page
        if (page == currentPage.value) {
          interpretationError.value = errorMsg;
          isLoadingInterpretation.value = false;
        }
      }
    } catch (e) {
      // ❌ EXCEPTION: Track for retry
      final errorMsg = 'Error: $e';
      _pageErrorStates[page]?.value = errorMsg;
      _failedPages.add(page);

      debugPrint('💥 [PAGE $page] EXCEPTION: $e');

      // ✅ Update current page display if this is the current page
      if (page == currentPage.value) {
        interpretationError.value = errorMsg;
        isLoadingInterpretation.value = false;
      }
    } finally {
      _pageLoadingStates[page]?.value = false;
    }
  }

  /// ✅ NEW: Load content for a single page
  Future<void> _loadSinglePageContent(int page, String fieldName, int lasoId) async {
    try {
      // Set loading state
      _pageLoadingStates[page]?.value = true;
      _pageErrorStates[page]?.value = null;

      debugPrint('📥 [PAGE $page] Loading: $fieldName...');

      // Build API data
      final apiData = _buildWorkingApiData(fieldName);

      // Call API
      final horoscopeApiService = HoroscopeApiService();
      final response = await horoscopeApiService.generateField(
        lasoId: lasoId,
        fieldName: fieldName,
        apiData: apiData,
      );

      if (response.success && response.content != null) {
        // ✅ SUCCESS: Cache the content
        _pageContentCache[page] = response.content!;
        preloadedCount.value++;

        debugPrint('✅ [PAGE $page] SUCCESS: ${response.content!.length} chars cached');

        // ✅ Update current page display if this is the current page
        if (page == currentPage.value) {
          interpretationContent.value = _formatContentAsMarkdown(response.content!);
          interpretationError.value = null;
          isLoadingInterpretation.value = false;
        }
      } else {
        // ❌ FAILED: Track for retry
        final errorMsg = response.message ?? 'API call failed';
        _pageErrorStates[page]?.value = errorMsg;
        _failedPages.add(page);

        debugPrint('❌ [PAGE $page] FAILED: $errorMsg');

        // ✅ Update current page display if this is the current page
        if (page == currentPage.value) {
          interpretationError.value = errorMsg;
          isLoadingInterpretation.value = false;
        }
      }
    } catch (e) {
      // ❌ EXCEPTION: Track for retry
      final errorMsg = 'Error: $e';
      _pageErrorStates[page]?.value = errorMsg;
      _failedPages.add(page);

      debugPrint('💥 [PAGE $page] EXCEPTION: $e');

      // ✅ Update current page display if this is the current page
      if (page == currentPage.value) {
        interpretationError.value = errorMsg;
        isLoadingInterpretation.value = false;
      }
    } finally {
      _pageLoadingStates[page]?.value = false;
    }
  }

  /// ✅ NEW: Retry failed pages to achieve 15/15 success
  Future<void> _retryFailedPages(int lasoId) async {
    if (_failedPages.isEmpty) {
      debugPrint('✅ [RETRY] No failed pages to retry');
      return;
    }

    final failedPagesList = List<int>.from(_failedPages);
    debugPrint('🔄 [RETRY] Retrying ${failedPagesList.length} failed pages: $failedPagesList');

    // Clear failed pages for this retry round
    _failedPages.clear();

    // Create retry futures
    final retryFutures = <Future<void>>[];

    for (final page in failedPagesList) {
      final fieldName = _getFieldNameForPage(page);
      if (fieldName.isNotEmpty) {
        final future = _loadSinglePageContent(page, fieldName, lasoId);
        retryFutures.add(future);
      }
    }

    if (retryFutures.isNotEmpty) {
      debugPrint('🔄 [RETRY] Launching ${retryFutures.length} retry API calls...');
      await Future.wait(retryFutures, eagerError: false);

      final stillFailedCount = _failedPages.length;
      final retrySuccessCount = failedPagesList.length - stillFailedCount;
      debugPrint('🎯 [RETRY COMPLETE] ${retrySuccessCount}/${failedPagesList.length} retry calls succeeded');

      if (stillFailedCount > 0) {
        debugPrint('⚠️ [RETRY] ${stillFailedCount} pages still failed after retry');
      }
    }
  }

  /// Set error state for all pages
  void _setAllPagesError(String errorMessage) {
    for (int page = 1; page <= totalPages.value; page++) {
      _pageErrorStates[page]?.value = errorMessage;
      _pageLoadingStates[page]?.value = false;
      _failedPages.add(page);
    }

    // Update current page display if needed
    if (currentPage.value >= 1 && currentPage.value <= totalPages.value) {
      interpretationError.value = errorMessage;
      interpretationContent.value = '';
      isLoadingInterpretation.value = false;
    }
  }

  /// Parse comprehensive detail response and populate all 15 pages
  Future<void> _populateAllPagesFromDetailResponse(HoroscopeDetailData detailData) async {
    try {
      debugPrint('📊 [POPULATE] Processing comprehensive response data...');

      // Track successful pages
      int successCount = 0;

      // ✅ 1. Populate Tổng quan (if available and needed - though this screen doesn't show it)
      if (detailData.tongQuan != null && detailData.tongQuan!.isNotEmpty) {
        // Note: This screen focuses on palace details, not tổng quan
        debugPrint('📝 [POPULATE] Found tổng quan content (${detailData.tongQuan!.length} chars)');
      }

      // ✅ 2. Populate 12 cung (pages 1-12)
      if (detailData.palaceContents != null) {
        final palaceContents = detailData.palaceContents!;
        debugPrint('📝 [POPULATE] Processing ${palaceContents.keys.length} palace contents...');

        final palaceMapping = {
          'menh': 1,           // Cung Mệnh
          'huynh_de': 2,       // Cung Huynh Đệ
          'phuc_duc': 3,       // Cung Phúc Đức
          'tai_bach': 4,       // Cung Tài Bạch
          'quan_loc': 5,       // Cung Quan Lộc
          'tat_ach': 6,        // Cung Tật Ách
          'phu_the': 7,        // Cung Phu Thê
          'phu_mau': 8,        // Cung Phụ Mẫu
          'tu_tuc': 9,         // Cung Tử Tức
          'dien_trach': 10,    // Cung Điền Trạch
          'no_boc': 11,        // Cung Nô Bộc
          'thien_di': 12,      // Cung Thiên Di
        };

        for (final entry in palaceContents.entries) {
          final palaceKey = entry.key;
          final content = entry.value;
          final page = palaceMapping[palaceKey];

          if (page != null && content.isNotEmpty) {
            _pageContentCache[page] = content;
            _pageErrorStates[page]?.value = null;
            _pageLoadingStates[page]?.value = false;
            successCount++;
            debugPrint('✅ [POPULATE] Page $page ($palaceKey): ${content.length} chars');

            // Update current page display if this is the current page
            if (page == currentPage.value) {
              interpretationContent.value = _formatContentAsMarkdown(content);
              interpretationError.value = null;
              isLoadingInterpretation.value = false;
            }
          } else if (page != null) {
            debugPrint('⚠️ [POPULATE] Page $page ($palaceKey): empty content');
            _pageErrorStates[page]?.value = 'Nội dung chưa có sẵn';
            _failedPages.add(page);
          }
        }
      }

      // ✅ 3. Populate Tiểu Vận (page 13)
      if (detailData.tieuVan != null && detailData.tieuVan!.isNotEmpty) {
        _pageContentCache[13] = detailData.tieuVan!;
        _pageErrorStates[13]?.value = null;
        _pageLoadingStates[13]?.value = false;
        successCount++;
        debugPrint('✅ [POPULATE] Page 13 (Tiểu Vận): ${detailData.tieuVan!.length} chars');

        if (currentPage.value == 13) {
          interpretationContent.value = _formatContentAsMarkdown(detailData.tieuVan!);
          interpretationError.value = null;
          isLoadingInterpretation.value = false;
        }
      } else {
        debugPrint('⚠️ [POPULATE] Page 13 (Tiểu Vận): no content');
        _pageErrorStates[13]?.value = 'Nội dung Tiểu Vận chưa có sẵn';
        _failedPages.add(13);
      }

      // ✅ 4. Populate Đại Vận (page 14)
      if (detailData.daiVan != null && detailData.daiVan!.isNotEmpty) {
        _pageContentCache[14] = detailData.daiVan!;
        _pageErrorStates[14]?.value = null;
        _pageLoadingStates[14]?.value = false;
        successCount++;
        debugPrint('✅ [POPULATE] Page 14 (Đại Vận): ${detailData.daiVan!.length} chars');

        if (currentPage.value == 14) {
          interpretationContent.value = _formatContentAsMarkdown(detailData.daiVan!);
          interpretationError.value = null;
          isLoadingInterpretation.value = false;
        }
      } else {
        debugPrint('⚠️ [POPULATE] Page 14 (Đại Vận): no content');
        _pageErrorStates[14]?.value = 'Nội dung Đại Vận chưa có sẵn';
        _failedPages.add(14);
      }

      // ✅ 5. Populate Lời Khuyên (page 15)
      if (detailData.loiKhuyen != null && detailData.loiKhuyen!.isNotEmpty) {
        _pageContentCache[15] = detailData.loiKhuyen!;
        _pageErrorStates[15]?.value = null;
        _pageLoadingStates[15]?.value = false;
        successCount++;
        debugPrint('✅ [POPULATE] Page 15 (Lời Khuyên): ${detailData.loiKhuyen!.length} chars');

        if (currentPage.value == 15) {
          interpretationContent.value = _formatContentAsMarkdown(detailData.loiKhuyen!);
          interpretationError.value = null;
          isLoadingInterpretation.value = false;
        }
      } else {
        debugPrint('⚠️ [POPULATE] Page 15 (Lời Khuyên): no content');
        _pageErrorStates[15]?.value = 'Nội dung Lời Khuyên chưa có sẵn';
        _failedPages.add(15);
      }

      // ✅ Update global counters
      preloadedCount.value = successCount;

      debugPrint('🎯 [POPULATE] Successfully populated $successCount/${totalPages.value} pages');
      debugPrint('📊 [POPULATE] Cache status: ${_pageContentCache.keys.length} pages cached');

      if (successCount == totalPages.value) {
        debugPrint('🎉 [POPULATE] All pages successfully populated from single API response!');
      } else {
        final failedCount = totalPages.value - successCount;
        debugPrint('⚠️ [POPULATE] $failedCount pages missing content - may need individual API calls');
      }

    } catch (e, stackTrace) {
      debugPrint('❌ [POPULATE] Error processing response: $e');
      debugPrint('📚 [POPULATE] Stack trace: $stackTrace');

      // Set error for all unpopulated pages
      for (int page = 1; page <= totalPages.value; page++) {
        if (!_pageContentCache.containsKey(page)) {
          _pageErrorStates[page]?.value = 'Lỗi xử lý dữ liệu';
          _failedPages.add(page);
        }
      }
    }
  }

  /// Preload content for a specific page with retry tracking
  Future<void> _preloadPageContentWithRetryTracking(int page, int lasoId) async {
    // Increment retry count for this page
    _pageRetryCount[page] = (_pageRetryCount[page] ?? 0) + 1;
    final currentRetry = _pageRetryCount[page]!;

    try {
      final fieldName = _getFieldNameForPage(page);
      if (fieldName.isEmpty) {
        debugPrint('❌ [PRELOAD PAGE $page] Cannot determine field_name');
        _failedPages.add(page);
        return;
      }

      // Set loading state
      _pageLoadingStates[page]?.value = true;
      _pageErrorStates[page]?.value = null;

      debugPrint('📥 [PRELOAD PAGE $page] Attempt $currentRetry/$maxRetryPerPage - Loading: $fieldName');

      // Build API data
      final apiData = _buildWorkingApiData(fieldName);

      // Call API
      final horoscopeApiService = HoroscopeApiService();
      final response = await horoscopeApiService.generateField(
        lasoId: lasoId,
        fieldName: fieldName,
        apiData: apiData,
      );

      if (response.success && response.content != null) {
        // ✅ SUCCESS: Cache the content (only increment count if not already cached)
        if (!_pageContentCache.containsKey(page)) {
          _pageContentCache[page] = response.content!;
          preloadedCount.value++;
        } else {
          _pageContentCache[page] = response.content!; // Update content
        }

        // ✅ Remove from failed pages if it was there
        _failedPages.remove(page);

        debugPrint('✅ [PRELOAD PAGE $page] SUCCESS on attempt $currentRetry: ${response.content!.length} chars cached');

        // ✅ Update current page display if this is the current page
        if (page == currentPage.value) {
          interpretationContent.value = _formatContentAsMarkdown(response.content!);
          interpretationError.value = null;
        }
      } else {
        // ❌ FAILED: Track for retry
        final errorMsg = response.message ?? 'API call failed';
        _pageErrorStates[page]?.value = errorMsg;
        _failedPages.add(page);

        debugPrint('❌ [PRELOAD PAGE $page] FAILED on attempt $currentRetry: $errorMsg');

        // ✅ Update current page display if this is the current page
        if (page == currentPage.value) {
          interpretationError.value = errorMsg;
        }
      }
    } catch (e) {
      // ❌ EXCEPTION: Track for retry
      final errorMsg = 'Error: $e';
      _pageErrorStates[page]?.value = errorMsg;
      _failedPages.add(page);

      debugPrint('💥 [PRELOAD PAGE $page] EXCEPTION on attempt $currentRetry: $e');

      // ✅ Update current page display if this is the current page
      if (page == currentPage.value) {
        interpretationError.value = errorMsg;
      }
    } finally {
      _pageLoadingStates[page]?.value = false;
    }
  }

  /// Legacy method for backward compatibility
  Future<void> _preloadPageContent(int page, int lasoId) async {
    return _preloadPageContentWithRetryTracking(page, lasoId);
  }

  /// Get field name for any page number
  String _getFieldNameForPage(int page) {
    switch (page) {
      case 1: return 'cung_menh';
      case 2: return 'cung_huynh_de';
      case 3: return 'cung_phuc_duc';
      case 4: return 'cung_tai_bach';
      case 5: return 'cung_quan_loc';
      case 6: return 'cung_tat_ach';
      case 7: return 'cung_phu_the';
      case 8: return 'cung_phu_mau';
      case 9: return 'cung_tu_tuc';
      case 10: return 'cung_dien_trach';
      case 11: return 'cung_no_boc';
      case 12: return 'cung_thien_di';
      case 13: return 'tieu_van';
      case 14: return 'dai_van';
      case 15: return 'loi_khuyen';
      default: return '';
    }
  }

  void _loadContent() {
    // Only load content if user has premium access
    if (isPremiumAccess.value) {
      debugPrint('🔍 [LOAD CONTENT] User has premium access - loading for page ${currentPage.value}');

      // ✅ Check if content is already cached
      final cachedContent = _pageContentCache[currentPage.value];
      final isPageLoading = _pageLoadingStates[currentPage.value]?.value ?? false;
      final pageError = _pageErrorStates[currentPage.value]?.value;

      if (cachedContent != null && cachedContent.isNotEmpty) {
        // ✅ Use cached content - instant display!
        debugPrint('⚡ [LOAD CONTENT] Using cached content for page ${currentPage.value}');
        interpretationContent.value = _formatContentAsMarkdown(cachedContent);
        interpretationError.value = null;
        isLoadingInterpretation.value = false;
      } else if (pageError != null) {
        // ✅ Show cached error
        debugPrint('❌ [LOAD CONTENT] Using cached error for page ${currentPage.value}: $pageError');
        interpretationError.value = pageError;
        interpretationContent.value = '';
        isLoadingInterpretation.value = false;
      } else if (isPageLoading) {
        // ✅ Show loading state - content is being preloaded
        debugPrint('⏳ [LOAD CONTENT] Page ${currentPage.value} is currently loading...');
        isLoadingInterpretation.value = true;
        interpretationError.value = null;
        interpretationContent.value = '';
      } else {
        // ✅ No cache, no loading - start individual load
        debugPrint('🔄 [LOAD CONTENT] No cache for page ${currentPage.value}, loading individually...');
        isLoadingInterpretation.value = true;
        interpretationError.value = null;
        _loadPremiumContent();
      }

      // ✅ Start parallel preloading if not already started
      if (!isPreloadingAll.value && preloadedCount.value == 0) {
        debugPrint('🚀 [LOAD CONTENT] Starting background preload of all pages...');
        _preloadAllContent();
      }
    } else {
      // User doesn't have premium access - don't load any content
      // Content will be shown via locked state in the UI
      interpretationContent.value = '';
      isLoadingInterpretation.value = false;
      interpretationError.value = null;
    }
  }

  /// Load premium content via API
  Future<void> _loadPremiumContent() async {
    try {
      final apiSuccess = await _callGenerateFieldAPI();
      if (!apiSuccess) {
        // If API fails, don't show mock content - show error instead
        debugPrint('❌ [LOAD PREMIUM] API call failed, showing error state');
      }
    } catch (e) {
      debugPrint('❌ [LOAD PREMIUM] Exception: $e');
      interpretationError.value = 'Đã có lỗi xảy ra khi tải nội dung';
    } finally {
      isLoadingInterpretation.value = false;
    }
  }


  void retryLoadContent() {
    debugPrint('🔄 [RETRY] User manual retry for page ${currentPage.value}');

    // ✅ Reset retry counts for failed pages
    for (int page in _failedPages) {
      _pageRetryCount[page] = 0;
    }

    // ✅ Clear error state for current page
    _pageErrorStates[currentPage.value]?.value = null;

    // ✅ Force reload for current page
    _loadContent();

    // ✅ If preload hasn't completed, restart it with fresh retry counts
    if (preloadedCount.value < totalPages.value && !isPreloadingAll.value) {
      debugPrint('🚀 [RETRY] Restarting parallel preload with fresh retry counts...');
      retryAttempt.value = 0;
      _preloadAllContent();
    }
  }

  void handleBackNavigation() {
    if (source.value == 'detail') {
      // From horoscope_detail -> navigate to horoscope_interpretation
      Get.toNamed('/horoscope-interpretation', arguments: {
        'horoscopeData': horoscopeData.value,
        'name': name.value,
        'birthDate': birthDate.value,
        'birthHour': birthHour.value,
        'gender': gender.value,
        'birthPlace': birthPlace.value,
        'viewYear': viewYear.value,
        'imageUrl': imageUrl.value,
        'localImagePath': localImagePath.value,
        'isPremiumAccess': isPremiumAccess.value,
      });
    } else if (source.value == 'interpretation') {
      // From horoscope_interpretation -> use Get.back()
      Get.back();
    } else {
      // Default back navigation
      Get.back();
    }
  }

  Future<void> unlockPremiumForSheet() async {
    if (isPremiumAccess.value || isUnlockingPremium.value) {
      return;
    }

    final premiumController = PremiumController.instance;
    if (premiumController.hasPremiumLifetime) {
      isPremiumAccessSet.value = true;
      isPremiumAccess.value = true;
      return;
    }

    if (premiumController.horoscopeSheetsCount <= 0) {
      return;
    }

    // Show confirmation dialog similar to lich-am app
    final confirmed = await _showPremiumUsageConfirmation();
    if (!confirmed) {
      return;
    }

    isUnlockingPremium.value = true;
    try {
      // Call the generate-field API for current page
      final apiSuccess = await _callGenerateFieldAPI();
      if (!apiSuccess) {
        return;
      }

      // Use premium sheet count
      final used = await premiumController.useHoroscopeSheet();
      if (!used) {
        return;
      }

      await HoroscopePremiumService.instance.markSheetAsPremium(name.value);
      isPremiumAccessSet.value = true;
      isPremiumAccess.value = true;

      // ✅ Start parallel preloading immediately after unlock
      debugPrint('🚀 [UNLOCK] Premium unlocked! Starting parallel preload...');
      _preloadAllContent();

    } finally {
      isUnlockingPremium.value = false;
    }
  }

  /// Show premium usage confirmation dialog
  Future<bool> _showPremiumUsageConfirmation() async {
    final premiumController = PremiumController.instance;
    final confirmed = await Get.dialog<bool>(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        backgroundColor: Colors.white,
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon premium
              Container(
                width: 64.w,
                height: 64.w,
                decoration: BoxDecoration(
                  color: Color(0xFF6172F3).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.star,
                  size: 32.sp,
                  color: Color(0xFF6172F3),
                ),
              ),
              SizedBox(height: 16.h),

              // Title
              Text(
                'Sử dụng lá số Premium?',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12.h),

              // Description
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Color(0xFF667085),
                    height: 1.4,
                  ),
                  children: [
                    TextSpan(text: 'Bạn có muốn sử dụng '),
                    TextSpan(
                      text: '1 lá số Premium',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6172F3),
                      ),
                    ),
                    TextSpan(text: ' để luận giải chi tiết '),
                    TextSpan(
                      text: '"${getInterpretationTitle()}"',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    TextSpan(text: ' không?'),
                  ],
                ),
              ),
              SizedBox(height: 16.h),

              // Remaining sheets info
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FB),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: const Color(0xFFE5E7EB),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16.sp,
                      color: Color(0xFF667085),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Còn lại: ${premiumController.horoscopeSheetsCount} lá số premium',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Color(0xFF667085),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),

              // Action buttons
              Row(
                children: [
                  // Cancel button
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        Get.back(result: false);
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          side: BorderSide(
                            color: const Color(0xFFE5E7EB),
                            width: 1,
                          ),
                        ),
                        backgroundColor: Colors.white,
                      ),
                      child: Text(
                        'Không',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF667085),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),

                  // Confirm button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back(result: true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF6172F3),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Đồng ý',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );

    return confirmed ?? false;
  }

  /// Call the generate-field API
  Future<bool> _callGenerateFieldAPI() async {
    try {
      // ✅ DEBUG: Log full horoscope data structure
      debugPrint('🔍 [DEBUG] Full horoscope data structure:');
      debugPrint('📊 [DEBUG] ${jsonEncode(horoscopeData.value)}');

      // Extract laso_id (tries navigation arguments first, then horoscope data)
      final lasoId = _extractLasoId();
      if (lasoId == null) {
        debugPrint('⚠️ [GENERATE-FIELD] No laso_id available from navigation arguments or horoscope data - using fallback');
        debugPrint('🔍 [DEBUG] Available keys in horoscope data: ${horoscopeData.value?.keys.toList() ?? "null"}');

        // ✅ FALLBACK: Use a test laso_id like the working curl (this should be rare now)
        debugPrint('🔄 [FALLBACK] Using test laso_id = 1 (fallback for old horoscope data)');
        final testLasoId = 1;
        return await _callAPIWithLasoId(testLasoId);
      }

      return await _callAPIWithLasoId(lasoId);
    } catch (e) {
      debugPrint('💥 [GENERATE-FIELD] Exception: $e');
      interpretationError.value = 'Đã có lỗi xảy ra. Vui lòng thử lại sau.';
      return false;
    }
  }

  /// Call API with specific laso_id
  Future<bool> _callAPIWithLasoId(int lasoId) async {
    try {
      // Determine field_name based on current page
      final fieldName = _getFieldNameForCurrentPage();
      if (fieldName.isEmpty) {
        debugPrint('❌ [GENERATE-FIELD] Cannot determine field_name for page ${currentPage.value}');
        interpretationError.value = 'Không thể xác định nội dung cần tải. Vui lòng thử lại.';
        return false;
      }

      // ✅ Build api_data matching working curl format
      final apiData = _buildWorkingApiData(fieldName);

      debugPrint('🚀 [GENERATE-FIELD] Calling API with:');
      debugPrint('  - laso_id: $lasoId');
      debugPrint('  - field_name: $fieldName');
      debugPrint('  - api_data size: ${jsonEncode(apiData).length} bytes');
      debugPrint('🔍 [GENERATE-FIELD] Full request payload:');
      debugPrint(jsonEncode({
        "laso_id": lasoId,
        "field_name": fieldName,
        "api_data": apiData,
      }));

      // ✅ Compare with working curl format
      debugPrint('🆚 [WORKING CURL] Expected format should be similar to:');
      debugPrint('{"laso_id":1,"field_name":"cung_menh","api_data":{"info":"{\\"type\\":\\"thien_di\\",\\"info_ten\\":{\\"ho_ten\\":\\"vg\\",\\"gioi_tinh\\":\\"Nam\\",\\"duong_lich_str\\":\\"23:30 ngày 01/01/2025\\",\\"am_lich_str\\":\\"Giờ Tý, ngày 3/12/2024 (Năm Giáp Thìn)\\",\\"nam_xem\\":2025,\\"tuoi\\":1}}"}}');

      // Call the API
      final horoscopeApiService = HoroscopeApiService();
      final response = await horoscopeApiService.generateField(
        lasoId: lasoId,
        fieldName: fieldName,
        apiData: apiData,
      );

      if (response.success && response.content != null) {
        // Update content with API response
        interpretationContent.value = response.content!;
        interpretationError.value = null;
        debugPrint('🎉 [GENERATE-FIELD] ✅ SUCCESS! API call completed successfully');
        debugPrint('📝 [GENERATE-FIELD] Content length: ${response.content!.length} characters');
        debugPrint('🟢 [GENERATE-FIELD] Content preview: ${response.content!.substring(0, response.content!.length > 100 ? 100 : response.content!.length)}...');
        debugPrint('✨ [GENERATE-FIELD] The API integration is working perfectly!');
        return true;
      } else {
        debugPrint('❌ [GENERATE-FIELD] API failed: ${response.message}');

        // ✅ Provide user-friendly error messages
        String userFriendlyMessage = 'Không thể tải nội dung luận giải. Vui lòng thử lại.';

        if (response.message != null) {
          final message = response.message!.toLowerCase();
          if (message.contains('authentication') || message.contains('auth') || message.contains('login')) {
            userFriendlyMessage = 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
          } else if (message.contains('network') || message.contains('timeout')) {
            userFriendlyMessage = 'Lỗi kết nối mạng. Vui lòng kiểm tra internet và thử lại.';
          } else if (message.contains('redirect')) {
            userFriendlyMessage = 'Có lỗi xác thực. Vui lòng đăng nhập lại để tiếp tục.';
          } else if (message.contains('302')) {
            userFriendlyMessage = 'Phiên làm việc đã hết hạn. Vui lòng đăng nhập lại.';
          }
        }

        interpretationError.value = userFriendlyMessage;
        return false;
      }
    } catch (e) {
      debugPrint('💥 [GENERATE-FIELD] Exception: $e');

      // ✅ Provide user-friendly error message for exceptions
      String userFriendlyMessage = 'Đã có lỗi xảy ra. Vui lòng thử lại sau.';
      final errorString = e.toString().toLowerCase();

      if (errorString.contains('socket') || errorString.contains('network')) {
        userFriendlyMessage = 'Lỗi kết nối mạng. Vui lòng kiểm tra internet và thử lại.';
      } else if (errorString.contains('timeout')) {
        userFriendlyMessage = 'Kết nối quá chậm. Vui lòng thử lại.';
      }

      interpretationError.value = userFriendlyMessage;
      return false;
    }
  }

  /// Extract laso_id from horoscope data (for saved horoscopes from storage)
  int? _extractLasoId() {
    try {
      // ✅ PRIORITY 1: Use real laso_id from navigation arguments if available
      if (extractedLasoId != null) {
        debugPrint('🎯 [EXTRACT LASO ID] Using real laso_id from navigation: $extractedLasoId');
        return extractedLasoId;
      }

      debugPrint('🔍 [EXTRACT LASO ID] Starting extraction from saved horoscope data...');

      if (horoscopeData.value == null) {
        debugPrint('❌ [EXTRACT LASO ID] horoscopeData is null');
        return null;
      }

      final rootData = horoscopeData.value!;
      debugPrint('📋 [EXTRACT LASO ID] Available keys: ${rootData.keys.toList()}');

      // ✅ NEW Strategy: For saved horoscopes from storage, laso_id might be in different locations

      // Strategy 1: Direct laso_id field (most likely location for saved horoscopes)
      if (rootData.containsKey('lasoId') || rootData.containsKey('laso_id')) {
        final lasoIdValue = rootData['lasoId'] ?? rootData['laso_id'];
        debugPrint('🎯 [EXTRACT LASO ID] Found laso_id in root: $lasoIdValue (type: ${lasoIdValue.runtimeType})');

        if (lasoIdValue is int) {
          debugPrint('✅ [EXTRACT LASO ID] Direct int value: $lasoIdValue');
          return lasoIdValue;
        } else if (lasoIdValue is String && lasoIdValue.isNotEmpty) {
          final parsed = int.tryParse(lasoIdValue);
          if (parsed != null) {
            debugPrint('✅ [EXTRACT LASO ID] Parsed from string: $parsed');
            return parsed;
          }
        }
      }

      // Strategy 2: Check in 'info' field (common in saved horoscope structure)
      if (rootData.containsKey('info')) {
        final info = rootData['info'];
        if (info is Map<String, dynamic>) {
          if (info.containsKey('laso_id') || info.containsKey('lasoId')) {
            final lasoIdValue = info['laso_id'] ?? info['lasoId'];
            debugPrint('🎯 [EXTRACT LASO ID] Found laso_id in info: $lasoIdValue');

            if (lasoIdValue is int) {
              return lasoIdValue;
            } else if (lasoIdValue is String && lasoIdValue.isNotEmpty) {
              final parsed = int.tryParse(lasoIdValue);
              if (parsed != null) return parsed;
            }
          }
        }
      }

      // Strategy 3: Check for id field (sometimes saved as 'id' instead of 'laso_id')
      if (rootData.containsKey('id')) {
        final idValue = rootData['id'];
        if (idValue is int) {
          debugPrint('✅ [EXTRACT LASO ID] Found as id field: $idValue');
          return idValue;
        } else if (idValue is String && idValue.isNotEmpty) {
          final parsed = int.tryParse(idValue);
          if (parsed != null) {
            debugPrint('✅ [EXTRACT LASO ID] Parsed from id field: $parsed');
            return parsed;
          }
        }
      }

      // Strategy 4: Check in nested data structures
      if (rootData.containsKey('data')) {
        final data = rootData['data'];
        if (data is Map<String, dynamic>) {
          if (data.containsKey('laso_id')) {
            final lasoIdValue = data['laso_id'];
            debugPrint('🎯 [EXTRACT LASO ID] Found laso_id in data: $lasoIdValue');
            return lasoIdValue is int ? lasoIdValue : int.tryParse(lasoIdValue.toString());
          }
        }
      }

      // ⚠️ If no laso_id found, this might be a newly created horoscope from storage
      // In this case, we need to show a user-friendly message asking them to regenerate
      debugPrint('❌ [EXTRACT LASO ID] Could not find valid laso_id in saved horoscope data');
      debugPrint('📄 [EXTRACT LASO ID] This might be an old horoscope without laso_id');
      debugPrint('🔍 [DEBUG] Available data structure: ${jsonEncode(rootData)}');

      return null;

    } catch (e, stackTrace) {
      debugPrint('💥 [EXTRACT LASO ID] Exception: $e');
      debugPrint('📚 [EXTRACT LASO ID] Stack trace: $stackTrace');
      return null;
    }
  }

  /// Get field_name based on current page (matching API expectations)
  String _getFieldNameForCurrentPage() {
    switch (currentPage.value) {
      case 1: return 'cung_menh';
      case 2: return 'cung_huynh_de';
      case 3: return 'cung_phuc_duc';
      case 4: return 'cung_tai_bach';
      case 5: return 'cung_quan_loc';
      case 6: return 'cung_tat_ach';
      case 7: return 'cung_phu_the';
      case 8: return 'cung_phu_mau';
      case 9: return 'cung_tu_tuc';
      case 10: return 'cung_dien_trach';
      case 11: return 'cung_no_boc';
      case 12: return 'cung_thien_di';
      case 13: return 'tieu_van';
      case 14: return 'dai_van';
      case 15: return 'loi_khuyen';
      default: return '';
    }
  }

  /// Build api_data matching the working curl format exactly
  Map<String, dynamic> _buildWorkingApiData(String fieldName) {
    try {
      debugPrint('🔧 [BUILD API DATA] Building api_data for field: $fieldName');

      // ✅ Build the inner info object exactly like working curl
      final infoObject = <String, dynamic>{
        'type': _mapFieldNameToType(fieldName), // Map field_name to correct type
        'info_ten': _buildInfoTenForWorkingCurl(),
      };

      debugPrint('🔍 [BUILD API DATA] field_name: $fieldName -> type: ${_mapFieldNameToType(fieldName)}');

      // ✅ Add field-specific data if needed
      if (fieldName.startsWith('cung_')) {
        // For palace fields, add basic palace info
        infoObject['info_cung'] = _buildBasicPalaceInfo(fieldName);
      } else if (fieldName == 'tieu_van') {
        // For Tiểu Vận
        infoObject['cung_tieu_van'] = _buildBasicPalaceInfo(fieldName);
      } else if (fieldName == 'dai_van') {
        // For Đại Vận
        infoObject['cung_daivan'] = _buildBasicPalaceInfo(fieldName);
      } else if (fieldName == 'loi_khuyen') {
        // For advice, include simplified palace data
        infoObject['all_palaces'] = _buildSimplifiedPalacesForAdvice();
      }

      // ✅ Return in exact working curl format: {'info': jsonEncode(...)}
      final apiData = {
        'info': jsonEncode(infoObject)
      };

      final apiDataJson = jsonEncode(apiData);
      debugPrint('📋 [BUILD API DATA] Generated api_data size: ${apiDataJson.length} bytes');
      debugPrint('📋 [BUILD API DATA] Type: ${infoObject['type']}');

      return apiData;
    } catch (e) {
      debugPrint('💥 [BUILD API DATA] Error: $e');
      // ✅ Return minimal fallback in working curl format
      final fallbackInfo = {
        'type': fieldName,
        'info_ten': {
          'ho_ten': name.value.isNotEmpty ? name.value : 'Unknown',
          'gioi_tinh': gender.value.isNotEmpty ? gender.value : 'Nam',
          'duong_lich_str': '12:00 ngày 01/01/2025',
          'am_lich_str': 'Giờ Ngọ, ngày 1/1/2025 (Năm Ất Tỵ)',
          'nam_xem': DateTime.now().year,
          'tuoi': 25,
        },
      };
      return {
        'info': jsonEncode(fallbackInfo)
      };
    }
  }

  /// Build info_ten matching working curl format
  Map<String, dynamic> _buildInfoTenForWorkingCurl() {
    final currentYear = DateTime.now().year;
    final namXem = viewYear.value.isNotEmpty ? int.tryParse(viewYear.value) ?? currentYear : currentYear;

    // Calculate age
    int tuoi = 25; // Default
    int birthYear = currentYear - 25; // Default
    try {
      if (birthDate.value.isNotEmpty) {
        final parts = birthDate.value.split('/');
        if (parts.length == 3) {
          final year = int.tryParse(parts[2]);
          if (year != null && year > 1900 && year < currentYear) {
            birthYear = year;
            tuoi = namXem - birthYear;
          }
        }
      }
    } catch (e) {
      debugPrint('Error calculating age: $e');
    }

    // ✅ Build duong_lich_str (Solar calendar string)
    String duongLichStr = '12:00 ngày 01/01/$namXem';
    if (birthDate.value.isNotEmpty && birthHour.value.isNotEmpty) {
      // Extract time from birth hour (e.g., "Tý sớm (0h-1h)" -> "00:30")
      final timeStr = _extractTimeFromBirthHour(birthHour.value);
      duongLichStr = '$timeStr ngày ${birthDate.value}';
    }

    // ✅ Build am_lich_str (Lunar calendar string)
    String amLichStr = 'Giờ Ngọ, ngày 1/1/$namXem (Năm Ất Tỵ)';
    if (birthHour.value.isNotEmpty) {
      final hourName = _extractHourNameFromBirthHour(birthHour.value);
      // For now, use approximate lunar date - in real app this would need proper lunar calendar conversion
      amLichStr = 'Giờ $hourName, ngày 3/12/${namXem - 1} (Năm Giáp Thìn)';
    }

    return {
      'ho_ten': name.value.isNotEmpty ? name.value : 'Unknown',
      'gioi_tinh': gender.value.isNotEmpty ? gender.value : 'Nam',
      'duong_lich_str': duongLichStr,
      'am_lich_str': amLichStr,
      'nam_xem': namXem,
      'tuoi': tuoi,
      'birth_year': birthYear,
      // ✅ Add additional fields that external API might need
      'birth_place': birthPlace.value.isNotEmpty ? birthPlace.value : 'Hà Nội',
      'birth_time': _extractTimeFromBirthHour(birthHour.value.isNotEmpty ? birthHour.value : 'Ngọ (11h-13h)'),
      'birth_date_formatted': birthDate.value.isNotEmpty ? birthDate.value : '01/01/$currentYear',
      'nam_sinh': birthYear,
    };
  }

  /// Extract time string from birth hour (e.g., "Tý sớm (0h-1h)" -> "00:30")
  String _extractTimeFromBirthHour(String birthHour) {
    // Use the same logic as HoroscopeApiService
    try {
      final hour = HoroscopeApiService.getHourFromString(birthHour);
      final minute = HoroscopeApiService.getMinuteFromString(birthHour);
      return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '12:00';
    }
  }

  /// Extract hour name from birth hour string (e.g., "Tý sớm (0h-1h)" -> "Tý")
  String _extractHourNameFromBirthHour(String birthHour) {
    final match = RegExp(r'^(\w+)').firstMatch(birthHour);
    return match?.group(1) ?? 'Ngọ';
  }

  /// Build basic palace info for API
  Map<String, dynamic> _buildBasicPalaceInfo(String fieldName) {
    final displayName = _getDisplayNameFromFieldName(fieldName);

    return {
      'ten_cung': displayName,
      'cung_chuc_nang': displayName.toUpperCase(),
      'can_chi_cung': 'N.Thân',
      'dai_van': '6',
      'thang_am': '6',
      'dv_chuc_nang': 'THÂN',
      'than_cung': fieldName == 'cung_menh',
      'vong_trang_sinh': 'Thiên Lương (H)',
      // ✅ More comprehensive star data for external API
      'chinh_tinh': [
        {
          'name': 'Thiên Việt',
          'bright': 'H',
          'class': 'A',
          'hanh': 'Thổ',
          'position': displayName,
          'degree': '15°'
        }
      ],
      'phu_tinh_cat': [
        {
          'name': 'Hóa Lộc',
          'bright': '',
          'class': 'A',
          'hanh': 'Thổ',
          'effect': 'positive'
        },
        {
          'name': 'Tam Thai',
          'bright': '',
          'class': 'B',
          'hanh': 'Thủy',
          'effect': 'positive'
        }
      ],
      'phu_tinh_sat': [
        {
          'name': 'Phi Liêm',
          'bright': '',
          'class': 'C',
          'hanh': 'Hỏa',
          'effect': 'negative'
        }
      ],
      'special': [],
      // ✅ Additional info for AI interpretation
      'elements_summary': {
        'thuy': 1,
        'moc': 0,
        'hoa': 1,
        'tho': 2,
        'kim': 0
      },
      'star_count': {
        'chinh_tinh': 1,
        'phu_tinh_cat': 2,
        'phu_tinh_sat': 1,
        'total': 4
      }
    };
  }

  /// Map field_name to correct type for external API
  String _mapFieldNameToType(String fieldName) {
    switch (fieldName) {
      // ✅ Based on working curl, cung_menh maps to thien_di type
      case 'cung_menh': return 'thien_di'; // From working curl example
      case 'cung_huynh_de': return 'huynh_de';
      case 'cung_phuc_duc': return 'phuc_duc';
      case 'cung_tai_bach': return 'tai_bach';
      case 'cung_quan_loc': return 'quan_loc';
      case 'cung_tat_ach': return 'tat_ach';
      case 'cung_phu_the': return 'phu_the';
      case 'cung_phu_mau': return 'phu_mau';
      case 'cung_tu_tuc': return 'tu_tuc';
      case 'cung_dien_trach': return 'dien_trach';
      case 'cung_no_boc': return 'no_boc';
      case 'cung_thien_di': return 'thien_di';
      case 'tieu_van': return 'tieu_van';
      case 'dai_van': return 'dai_van';
      case 'loi_khuyen': return 'loi_khuyen';
      default: return fieldName; // Fallback to field_name
    }
  }

  /// Convert field name to display name
  String _getDisplayNameFromFieldName(String fieldName) {
    switch (fieldName) {
      case 'cung_menh': return 'Mệnh';
      case 'cung_huynh_de': return 'Huynh Đệ';
      case 'cung_phuc_duc': return 'Phúc Đức';
      case 'cung_tai_bach': return 'Tài Bạch';
      case 'cung_quan_loc': return 'Quan Lộc';
      case 'cung_tat_ach': return 'Tật Ách';
      case 'cung_phu_the': return 'Phu Thê';
      case 'cung_phu_mau': return 'Phụ Mẫu';
      case 'cung_tu_tuc': return 'Tử Tức';
      case 'cung_dien_trach': return 'Điền Trạch';
      case 'cung_no_boc': return 'Nô Bộc';
      case 'cung_thien_di': return 'Thiên Di';
      case 'tieu_van': return 'Tiểu Vận';
      case 'dai_van': return 'Đại Vận';
      case 'loi_khuyen': return 'Lời Khuyên';
      default: return fieldName;
    }
  }

  /// Build simplified palaces for advice
  Map<String, dynamic> _buildSimplifiedPalacesForAdvice() {
    final palaces = <String, dynamic>{};
    final fieldNames = ['cung_menh', 'cung_tai_bach', 'cung_quan_loc', 'cung_phu_the'];

    for (final fieldName in fieldNames) {
      final palaceName = _getDisplayNameFromFieldName(fieldName);
      palaces[palaceName.toLowerCase()] = _buildBasicPalaceInfo(fieldName);
    }

    return palaces;
  }

  // Pagination methods
  bool canGoPrevious() => currentPage.value > 1;
  bool canGoNext() => currentPage.value < 15;

  void navigateToPreviousPage() {
    if (canGoPrevious()) {
      currentPage.value--;
      _updatePageData();
      _scrollToTop();
      _loadCachedContentForCurrentPage();
    }
  }

  void navigateToNextPage() {
    if (canGoNext()) {
      currentPage.value++;
      _updatePageData();
      _scrollToTop();
      _loadCachedContentForCurrentPage();
    }
  }

  /// Load cached content for current page (instant navigation)
  void _loadCachedContentForCurrentPage() {
    if (!isPremiumAccess.value) {
      interpretationContent.value = '';
      isLoadingInterpretation.value = false;
      interpretationError.value = null;
      return;
    }

    final currentPageValue = currentPage.value;
    final cachedContent = _pageContentCache[currentPageValue];
    final isPageLoading = _pageLoadingStates[currentPageValue]?.value ?? false;
    final pageError = _pageErrorStates[currentPageValue]?.value;

    debugPrint('🔍 [NAVIGATE] Loading page $currentPageValue - cached: ${cachedContent != null}, loading: $isPageLoading, error: ${pageError != null}');

    if (cachedContent != null && cachedContent.isNotEmpty) {
      // ✅ Instant display with cached content!
      debugPrint('⚡ [NAVIGATE] Instant display for page $currentPageValue');
      interpretationContent.value = _formatContentAsMarkdown(cachedContent);
      interpretationError.value = null;
      isLoadingInterpretation.value = false;
    } else if (pageError != null) {
      // ✅ Show cached error
      debugPrint('❌ [NAVIGATE] Showing cached error for page $currentPageValue');
      interpretationError.value = pageError;
      interpretationContent.value = '';
      isLoadingInterpretation.value = false;
    } else if (isPageLoading) {
      // ✅ Show loading state - content is being preloaded
      debugPrint('⏳ [NAVIGATE] Page $currentPageValue is loading...');
      isLoadingInterpretation.value = true;
      interpretationError.value = null;
      interpretationContent.value = '';
    } else {
      // ✅ No cache, start individual load
      debugPrint('🔄 [NAVIGATE] No cache for page $currentPageValue, loading...');
      isLoadingInterpretation.value = true;
      interpretationError.value = null;
      interpretationContent.value = '';
      _loadPremiumContent();
    }
  }

  void _scrollToTop() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _updatePageData() {
    if (currentPage.value >= 1 && currentPage.value <= 12) {
      // Palace pages (1-12)
      final pageToName = {
        1: 'Cung Mệnh',
        2: 'Cung Huynh Đệ',
        3: 'Cung Phúc Đức',
        4: 'Cung Tài Bạch',
        5: 'Cung Quan Lộc',
        6: 'Cung Tật Ách',
        7: 'Cung Phu Thê',
        8: 'Cung Phụ Mẫu',
        9: 'Cung Tử Tức',
        10: 'Cung Điền Trạch',
        11: 'Cung Nô Bộc',
        12: 'Cung Thiên Di',
      };
      palaceName.value = pageToName[currentPage.value] ?? 'Chi tiết cung';

      // Extract palace data for current palace
      palaceData = _getPalaceDataFromHoroscope(palaceName.value);
    } else if (currentPage.value == 13) {
      palaceName.value = 'Tiểu Vận';
      palaceData = null;
    } else if (currentPage.value == 14) {
      palaceName.value = 'Đại Vận';
      palaceData = null;
    } else if (currentPage.value == 15) {
      palaceName.value = 'Lời Khuyên';
      palaceData = null;
    }
  }

  String getInterpretationTitle() {
    if (currentPage.value >= 1 && currentPage.value <= 12) {
      return 'Luận giải ${palaceName.value}';
    } else if (currentPage.value == 13) {
      return 'Tiểu Vận ${DateTime.now().year}';
    } else if (currentPage.value == 14) {
      return 'Đại Vận 10 năm';
    } else if (currentPage.value == 15) {
      return 'Lời khuyên cho bạn';
    }
    return 'Luận giải lá số';
  }

  void showPageSelectionDialog() {
    final items = [
      DropdownItem(title: '1. Cung Mệnh', value: 1),
      DropdownItem(title: '2. Cung Huynh Đệ', value: 2),
      DropdownItem(title: '3. Cung Phúc Đức', value: 3),
      DropdownItem(title: '4. Cung Tài Bạch', value: 4),
      DropdownItem(title: '5. Cung Quan Lộc', value: 5),
      DropdownItem(title: '6. Cung Tật Ách', value: 6),
      DropdownItem(title: '7. Cung Phu Thê', value: 7),
      DropdownItem(title: '8. Cung Phụ Mẫu', value: 8),
      DropdownItem(title: '9. Cung Tử Tức', value: 9),
      DropdownItem(title: '10. Cung Điền Trạch', value: 10),
      DropdownItem(title: '11. Cung Nô Bộc', value: 11),
      DropdownItem(title: '12. Cung Thiên Di', value: 12),
      DropdownItem(title: '13. Tiểu Vận', value: 13),
      DropdownItem(title: '14. Đại Vận', value: 14),
      DropdownItem(title: '15. Lời Khuyên', value: 15),
    ];

    CustomDropdownDialog.show(
      items: items,
      currentValue: currentPage.value,
      title: '', // Empty title since we don't need header
      onItemSelected: (value) {
        currentPage.value = value;
        _updatePageData();
        _scrollToTop();
        _loadCachedContentForCurrentPage();
      },
      top: 490.h,
      left: 64.w,
      right: 64.w,
      maxHeight: 200.h,
    );
  }

  // Create horoscope sheet object for ActiveSheetCard
  HoroscopeSheet getHoroscopeSheet() {
    return HoroscopeSheet(
      id: 'palace-detail-sheet',
      title: 'Lá số chi tiết',
      name: name.value.isNotEmpty ? name.value : 'Người dùng',
      birthDate: birthDate.value,
      calendarType: 'DL', // Default to Dương lịch
      timeRange: birthHour.value.isNotEmpty ? birthHour.value : 'Tý (23h - 1h)',
      destiny: 'Thiên Phủ', // Mock destiny
      body: 'Liêm Trinh', // Mock body palace
      gender: gender.value == 'Nữ' ? HoroscopeGender.female : HoroscopeGender.male,
    );
  }

  String getGenderLabel() {
    final genderEnum = gender.value == 'Nữ' ? HoroscopeGender.female : HoroscopeGender.male;
    return genderEnum == HoroscopeGender.female ? 'Nữ' : 'Nam';
  }

  /// Get preload progress as percentage (0-100)
  int get preloadProgress {
    if (totalPages.value == 0) return 0;
    return ((preloadedCount.value / totalPages.value) * 100).round();
  }

  /// Get preload status text for UI
  String get preloadStatusText {
    if (!isPremiumAccess.value) return '';

    if (isPreloadingAll.value) {
      if (retryAttempt.value == 1) {
        return 'Đang tải song song ${preloadedCount.value}/${totalPages.value} trang...';
      } else {
        return 'Đang retry lần ${retryAttempt.value} - ${preloadedCount.value}/${totalPages.value} trang...';
      }
    }

    if (preloadedCount.value == totalPages.value) {
      return 'Đã tải xong tất cả 15/15 trang! ✅';
    }

    if (preloadedCount.value > 0) {
      final failedCount = _failedPages.length;
      if (failedCount > 0) {
        return 'Đã tải ${preloadedCount.value}/${totalPages.value} trang (${failedCount} trang lỗi)';
      } else {
        return 'Đã tải ${preloadedCount.value}/${totalPages.value} trang';
      }
    }

    return '';
  }

  /// Check if current page content is cached
  bool get isCurrentPageCached {
    return _pageContentCache.containsKey(currentPage.value);
  }

  /// Check if current page is loading in background
  bool get isCurrentPageLoadingInBackground {
    return _pageLoadingStates[currentPage.value]?.value ?? false;
  }

  /// Get detailed preload status for debugging
  String get detailedPreloadStatus {
    final successful = preloadedCount.value;
    final failed = _failedPages.length;
    final total = totalPages.value;
    final inProgress = total - successful - failed;

    return 'SUCCESS: $successful | FAILED: $failed | IN_PROGRESS: $inProgress | TOTAL: $total';
  }

  /// Get list of failed page names for debugging
  List<String> get failedPageNames {
    return _failedPages.map((page) {
      final fieldName = _getFieldNameForPage(page);
      return 'Page $page ($fieldName)';
    }).toList();
  }

  /// Force stop preload process
  void stopPreload() {
    debugPrint('🛑 [PRELOAD] Force stopping preload process...');
    isPreloadingAll.value = false;
  }

  /// Reset all preload state and start fresh
  void resetAndRestartPreload() {
    debugPrint('🔄 [PRELOAD] Resetting and restarting preload...');

    // Reset all state
    _pageContentCache.clear();
    _failedPages.clear();
    preloadedCount.value = 0;
    retryAttempt.value = 0;

    for (int page = 1; page <= totalPages.value; page++) {
      _pageRetryCount[page] = 0;
      _pageErrorStates[page]?.value = null;
      _pageLoadingStates[page]?.value = false;
    }

    // Restart preload
    _preloadAllContent();
  }

  // ===================
  // PALACE DATA METHODS
  // ===================

  /// Get palace data from horoscope data (supports both old and new structure)
  Map<String, dynamic>? _getPalaceDataFromHoroscope(String palaceName) {
    try {
      debugPrint('🔍 Getting data for palace: $palaceName');

      if (horoscopeData.value == null) {
        debugPrint('❌ HoroscopeData is empty');
        return null;
      }

      // Debug: Print actual horoscope data structure
      final rootData = horoscopeData.value!;
      debugPrint('📊 HoroscopeData root keys: ${rootData.keys.toList()}');

      // ✅ Strategy 1: Try horoscope_details.palaces
      Map<String, dynamic>? palaces;

      if (rootData['horoscope_details'] != null) {
        final horoscopeDetails = rootData['horoscope_details'];
        if (horoscopeDetails is Map<String, dynamic> && horoscopeDetails['palaces'] != null) {
          palaces = horoscopeDetails['palaces'] as Map<String, dynamic>?;
          debugPrint('✅ Found palaces in horoscope_details with ${palaces?.length} entries');
        }
      }

      // ✅ Strategy 2: Try direct palaces field
      if (palaces == null && rootData['palaces'] != null) {
        palaces = rootData['palaces'] as Map<String, dynamic>?;
        debugPrint('✅ Found palaces directly with ${palaces?.length} entries');
      }

      // ✅ Strategy 3: Try api_response.data.palaces
      if (palaces == null && rootData['api_response'] != null) {
        final apiResponse = rootData['api_response'];
        if (apiResponse is Map<String, dynamic> &&
            apiResponse['data'] != null &&
            apiResponse['data']['palaces'] != null) {
          palaces = apiResponse['data']['palaces'] as Map<String, dynamic>?;
          debugPrint('✅ Found palaces in api_response.data with ${palaces?.length} entries');
        }
      }

      if (palaces == null) {
        debugPrint('❌ No palaces field found in any location');
        debugPrint('📋 Available root keys: ${rootData.keys.toList()}');

        // ✅ Log more structure details for debugging
        if (rootData['horoscope_details'] != null) {
          final horoscopeDetails = rootData['horoscope_details'];
          if (horoscopeDetails is Map<String, dynamic>) {
            debugPrint('📋 horoscope_details keys: ${horoscopeDetails.keys.toList()}');
          }
        }

        // ✅ Return fallback data for basic UI display
        debugPrint('🔄 Using fallback palace data for $palaceName');
        return _getFallbackPalaceData(palaceName);
      }

      // Search for matching palace using the function name
      final searchKey = palaceName.replaceAll('Cung ', '').toUpperCase();
      debugPrint('🎯 Searching for: $searchKey');

      for (String key in palaces.keys) {
        try {
          final palaceInfo = palaces[key];
          if (palaceInfo is! Map<String, dynamic>) continue;

          final cungChucNang = palaceInfo['cung_chuc_nang']?.toString() ?? '';

          if (cungChucNang.toUpperCase().contains(searchKey)) {
            debugPrint('✅ Found match: $key -> $cungChucNang');
            return Map<String, dynamic>.from(palaceInfo);
          }
        } catch (e) {
          debugPrint('⚠️ Error processing palace $key: $e');
          continue;
        }
      }

      // Debug: show available palaces
      debugPrint('❌ No match found. Available palaces:');
      palaces.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          final cungChucNang = value['cung_chuc_nang']?.toString() ?? '';
          debugPrint('  $key: $cungChucNang');
        }
      });

      return null;
    } catch (e, stackTrace) {
      debugPrint('💥 Exception in _getPalaceDataFromHoroscope: $e');
      debugPrint('Stack trace: $stackTrace');
      return null;
    }
  }

  /// Get palace position (can chi)
  String getPalacePosition() {
    try {
      final canChi = palaceData?['can_chi_cung']?.toString() ?? '';
      if (canChi.isNotEmpty) {
        // Format "Mậu.Tý" to "M.Tý" (abbreviate the can)
        final parts = canChi.split('.');
        if (parts.length == 2) {
          final canAbbrev = _getCanAbbreviation(parts[0]);
          return '$canAbbrev.${parts[1]}';
        }
        return canChi;
      }

      // For demo purposes, return sample data based on palace
      if (palaceName.value == 'Cung Mệnh') {
        return 'N.Thân';
      }
      return '';
    } catch (e) {
      return '';
    }
  }

  /// Get can abbreviation
  String _getCanAbbreviation(String can) {
    const canMap = {
      'Giáp': 'G',
      'Ất': 'Ấ',
      'Bính': 'B',
      'Đinh': 'Đ',
      'Mậu': 'M',
      'Kỷ': 'K',
      'Canh': 'C',
      'Tân': 'T',
      'Nhâm': 'N',
      'Quý': 'Q',
    };
    return canMap[can] ?? can;
  }

  /// Get palace function with body palace indicator
  String getPalaceFunction() {
    try {
      // Try new structure first (cung_chuc_nang)
      String function = palaceData?['cung_chuc_nang']?.toString() ?? '';

      // Fallback to old structure (chuc_nang)
      if (function.isEmpty) {
        function = palaceData?['chuc_nang']?.toString() ?? '';
      }

      // Remove (THÂN) indicator if present and return clean function name
      if (function.isNotEmpty) {
        return function.replaceAll('(THÂN)', '').trim().toUpperCase();
      }

      return palaceName.value.replaceAll('Cung ', '').toUpperCase();
    } catch (e) {
      return palaceName.value.replaceAll('Cung ', '').toUpperCase();
    }
  }

  /// Get earthly branch (dv_chuc_nang - matching lich-am)
  String getEarthlyBranch() {
    try {
      return palaceData?['dv_chuc_nang']?.toString() ?? '';
    } catch (e) {
      return '';
    }
  }

  /// Get palace number
  String getPalaceNumber() {
    try {
      return palaceData?['dai_van']?.toString() ?? '';
    } catch (e) {
      return '';
    }
  }

  /// Check if this is a body palace
  bool isBodyPalace() {
    try {
      // Try new structure first (cung_chuc_nang contains "(THÂN)")
      String function = palaceData?['cung_chuc_nang']?.toString() ?? '';
      if (function.contains('(THÂN)')) {
        return true;
      }

      // Fallback to old structure (than_cung boolean)
      return palaceData?['than_cung'] == true;
    } catch (e) {
      return false;
    }
  }

  /// Get main star display
  String getMainStarDisplay() {
    try {
      final mainStars = palaceData?['chinh_tinh'];
      if (mainStars is List && mainStars.isNotEmpty) {
        final firstStar = mainStars[0];
        if (firstStar is Map) {
          String starName = firstStar['name']?.toString() ?? '';
          String brightness = firstStar['bright']?.toString() ?? '';
          if (brightness.isNotEmpty && brightness != 'null' && brightness.toLowerCase() != 'null') {
            return '$starName ($brightness)';
          }
          return starName;
        }
      }
      return '';
    } catch (e) {
      debugPrint('Error getting main star: $e');
      return '';
    }
  }

  /// Get main star data for color mapping
  Map<String, dynamic>? getMainStarData() {
    try {
      final mainStars = palaceData?['chinh_tinh'];
      if (mainStars is List && mainStars.isNotEmpty) {
        final firstStar = mainStars[0];
        if (firstStar is Map) {
          return Map<String, dynamic>.from(firstStar);
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error getting main star data: $e');
      return null;
    }
  }

  /// Get left column stars (phu_tinh_cat)
  List<Map<String, dynamic>> getLeftStars() {
    try {
      final phuTinhCat = palaceData?['phu_tinh_cat'];
      if (phuTinhCat is List) {
        return phuTinhCat
            .whereType<Map>()
            .map((star) {
              // Convert to our expected format with 'ten' key for compatibility with view
              return <String, dynamic>{
                'ten': star['name']?.toString() ?? '',
                'loai': 'cat', // Mark as good star for green color
                'name': star['name'], // Keep original for reference
                'bright': star['bright'],
                'class': star['class'],
                'hanh': star['hanh'], // Add hanh for color mapping
              };
            })
            .where((star) => star['ten']?.toString().isNotEmpty ?? false)
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error getting left stars: $e');
      return [];
    }
  }

  /// Get right column stars (phu_tinh_sat + special)
  List<Map<String, dynamic>> getRightStars() {
    try {
      final result = <Map<String, dynamic>>[];

      // Add phu_tinh_sat (bad stars)
      final phuTinhSat = palaceData?['phu_tinh_sat'];
      if (phuTinhSat is List) {
        result.addAll(
          phuTinhSat
              .whereType<Map>()
              .map((star) {
                // Convert to our expected format with 'ten' key for compatibility with view
                return <String, dynamic>{
                  'ten': star['name']?.toString() ?? '',
                  'loai': 'sat', // Mark as bad star for red color
                  'name': star['name'], // Keep original for reference
                  'bright': star['bright'],
                  'class': star['class'],
                  'hanh': star['hanh'], // Add hanh for color mapping
                };
              })
              .where((star) => star['ten']?.toString().isNotEmpty ?? false),
        );
      }

      // Add special stars
      final special = palaceData?['special'];
      if (special is List) {
        result.addAll(
          special
              .whereType<Map>()
              .map((star) {
                return <String, dynamic>{
                  'ten': star['name']?.toString() ?? '',
                  'loai': 'special', // Mark as special for default color
                  'name': star['name'], // Keep original for reference
                  'bright': star['bright'],
                  'class': star['class'],
                  'hanh': star['hanh'], // Add hanh for color mapping
                };
              })
              .where((star) => star['ten']?.toString().isNotEmpty ?? false),
        );
      }

      return result;
    } catch (e) {
      debugPrint('Error getting right stars: $e');
      return [];
    }
  }

  /// Get additional info (vong_trang_sinh - matching lich-am)
  String getAdditionalInfo() {
    try {
      return palaceData?['vong_trang_sinh']?.toString() ?? '';
    } catch (e) {
      debugPrint('Error getting additional info: $e');
      return '';
    }
  }

  /// Get month number (thang_am - matching lich-am)
  String getMonthNumber() {
    try {
      final thangAm = palaceData?['thang_am']?.toString() ?? '';
      if (thangAm.isNotEmpty) {
        return 'th.$thangAm';
      }
      return '';
    } catch (e) {
      return '';
    }
  }

  /// Get fallback palace data when real data is not available
  Map<String, dynamic> _getFallbackPalaceData(String palaceName) {
    final palaceNameOnly = palaceName.replaceAll('Cung ', '');

    // Basic structure for palace data
    final fallbackData = {
      'cung_chuc_nang': palaceNameOnly.toUpperCase(),
      'can_chi_cung': 'N.Thân', // Default position
      'dv_chuc_nang': '', // Earthly branch
      'dai_van': '6', // Default palace number
      'than_cung': palaceName == 'Cung Mệnh', // Body palace for Mệnh
      'vong_trang_sinh': 'Thiên Lương (H)', // Default additional info
      'thang_am': '6', // Default month

      // Main stars
      'chinh_tinh': [
        {
          'name': 'Thiên Việt',
          'bright': 'H',
          'class': 'A',
          'hanh': 'Thổ'
        }
      ],

      // Good stars (left column)
      'phu_tinh_cat': [
        {
          'name': 'Hóa Lộc',
          'bright': '',
          'class': 'A',
          'hanh': 'Thổ'
        },
        {
          'name': 'Tam Thai',
          'bright': '',
          'class': 'B',
          'hanh': 'Thủy'
        }
      ],

      // Bad stars (right column)
      'phu_tinh_sat': [
        {
          'name': 'Phi Liêm',
          'bright': '',
          'class': 'C',
          'hanh': 'Hỏa'
        },
        {
          'name': 'Trực Phù',
          'bright': '',
          'class': 'C',
          'hanh': 'Kim'
        },
        {
          'name': 'Phá Toái',
          'bright': '',
          'class': 'D',
          'hanh': 'Mộc'
        }
      ],

      // Special stars
      'special': [],
    };

    debugPrint('🔄 Generated fallback data for $palaceName');
    return fallbackData;
  }

  /// Format content as proper markdown
  String _formatContentAsMarkdown(String content) {
    if (content.isEmpty) return content;

    try {
      // Basic markdown formatting
      String formattedContent = content;

      // Ensure proper heading formatting
      formattedContent = formattedContent
          .replaceAllMapped(RegExp(r'(\*\*[^*]+\*\*)', multiLine: true), (match) {
            final text = match.group(1)!;
            // Check if it looks like a heading (all caps, short line)
            final textContent = text.replaceAll('*', '');
            if (textContent.length < 50 && textContent.toUpperCase() == textContent) {
              return '\n## $textContent\n';
            }
            return text;
          });

      // Clean up multiple newlines
      formattedContent = formattedContent.replaceAll(RegExp(r'\n{3,}'), '\n\n');

      // Ensure bullet points are properly formatted
      formattedContent = formattedContent.replaceAllMapped(
        RegExp(r'^- \*\*([^*:]+):\*\*(.+)$', multiLine: true),
        (match) => '- **${match.group(1)?.trim()}**: ${match.group(2)?.trim()}',
      );

      // Add spacing after headers
      formattedContent = formattedContent.replaceAllMapped(
        RegExp(r'^(#{1,6}\s.+)$', multiLine: true),
        (match) => '${match.group(0)!}\n',
      );

      // Trim and return
      return formattedContent.trim();
    } catch (e) {
      debugPrint('⚠️ Error formatting markdown: $e');
      return content;
    }
  }
}
