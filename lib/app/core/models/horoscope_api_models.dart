/// Model for horoscope API input data
class HoroscopeInput {
  final String deviceId;
  final String hoTen;
  final String gioiTinh;
  final int namXem;
  final int dlNgay;
  final int dlThang;
  final int dlNam;
  final int dlGio;
  final int dlPhut;
  final String? location;

  HoroscopeInput({
    required this.deviceId,
    required this.hoTen,
    required this.gioiTinh,
    required this.namXem,
    required this.dlNgay,
    required this.dlThang,
    required this.dlNam,
    required this.dlGio,
    this.dlPhut = 0,
    this.location,
  });

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'ho_ten': hoTen,
      'gioi_tinh': gioiTinh,
      'nam_xem': namXem,
      'dl_ngay': dlNgay,
      'dl_thang': dlThang,
      'dl_nam': dlNam,
      'dl_gio': dlGio,
      'dl_phut': dlPhut,
    };
  }
}

/// Model for horoscope API response
class HoroscopeResponse {
  final bool success;
  final HoroscopeData? data;
  final String? message;
  final int? lasoId;

  HoroscopeResponse({
    required this.success,
    this.data,
    this.message,
    this.lasoId,
  });

  factory HoroscopeResponse.fromJson(Map<String, dynamic> json) {
    return HoroscopeResponse(
      success: json['success'] ?? false,
      data: json['data'] != null ? HoroscopeData.fromJson(json['data']) : null,
      message: json['message'],
      lasoId: json['laso_id'] is int ? json['laso_id'] : int.tryParse(json['laso_id']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      if (data != null) 'data': data!.toJson(),
      if (message != null) 'message': message,
      if (lasoId != null) 'laso_id': lasoId,
    };
  }
}

/// Model for horoscope data in response
class HoroscopeData {
  final String? imageUrl;
  final Map<String, dynamic>? inputSummary;
  final Map<String, dynamic>? horoscopeDetails;

  HoroscopeData({
    this.imageUrl,
    this.inputSummary,
    this.horoscopeDetails,
  });

  factory HoroscopeData.fromJson(Map<String, dynamic> json) {
    // Handle new API response structure
    Map<String, dynamic>? apiResponseData;

    // Check if we have the nested structure: data.laso.api_response.data
    if (json['laso'] != null &&
        json['laso']['api_response'] != null &&
        json['laso']['api_response']['data'] != null) {
      apiResponseData = json['laso']['api_response']['data'];
    } else {
      // Fallback to direct structure
      apiResponseData = json;
    }

    return HoroscopeData(
      imageUrl: apiResponseData?['image_url'],
      inputSummary: apiResponseData?['input_summary'],
      horoscopeDetails: apiResponseData?['laso_details'] ?? apiResponseData?['horoscope_details'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (imageUrl != null) 'image_url': imageUrl,
      if (inputSummary != null) 'input_summary': inputSummary,
      if (horoscopeDetails != null) 'horoscope_details': horoscopeDetails,
    };
  }
}

/// Model for tổng quan API response
class TongQuanResponse {
  final bool success;
  final String? content;
  final String? message;
  final Map<String, dynamic>? data;

  TongQuanResponse({
    required this.success,
    this.content,
    this.message,
    this.data,
  });

  factory TongQuanResponse.fromJson(Map<String, dynamic> json) {
    // Try multiple possible content field names from different API versions
    String? content = json['content'] ??
                     json['generated_content'] ??
                     json['data']?['content'] ??
                     json['data']?['generated_content'];

    return TongQuanResponse(
      success: json['success'] ?? false,
      content: content,
      message: json['message'],
      data: json['data'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      if (content != null) 'content': content,
      if (message != null) 'message': message,
      if (data != null) 'data': data,
    };
  }
}

/// Model for generate-field API response (palace interpretations)
class GenerateFieldResponse {
  final bool success;
  final String? content;
  final String? message;
  final String? fieldName;
  final Map<String, dynamic>? data;

  GenerateFieldResponse({
    required this.success,
    this.content,
    this.message,
    this.fieldName,
    this.data,
  });

  factory GenerateFieldResponse.fromJson(Map<String, dynamic> json) {
    // Try multiple possible content field names from different API versions
    String? content = json['content'] ??
                     json['generated_content'] ??
                     json['responseObject'] ??
                     json['data']?['content'] ??
                     json['data']?['generated_content'] ??
                     json['data']?['responseObject'];

    return GenerateFieldResponse(
      success: json['success'] ?? false,
      content: content,
      message: json['message'],
      fieldName: json['field_name'],
      data: json['data'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      if (content != null) 'content': content,
      if (message != null) 'message': message,
      if (fieldName != null) 'field_name': fieldName,
      if (data != null) 'data': data,
    };
  }
}

/// Model for comprehensive horoscope detail API response
class HoroscopeDetailResponse {
  final bool success;
  final HoroscopeDetailData? data;
  final String? message;
  final bool? isPremium;

  HoroscopeDetailResponse({
    required this.success,
    this.data,
    this.message,
    this.isPremium,
  });

  factory HoroscopeDetailResponse.fromJson(Map<String, dynamic> json) {
    return HoroscopeDetailResponse(
      success: json['success'] ?? false,
      data: json['data'] != null ? HoroscopeDetailData.fromJson(json['data']) : null,
      message: json['message'],
      isPremium: json['ispremium'] ?? json['data']?['ispremium'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      if (data != null) 'data': data!.toJson(),
      if (message != null) 'message': message,
      if (isPremium != null) 'ispremium': isPremium,
    };
  }
}

/// Model for the comprehensive horoscope detail data
class HoroscopeDetailData {
  final String? imageUrl;
  final Map<String, dynamic>? lasoData;
  final String? tongQuan; // Overview content
  final Map<String, String>? palaceContents; // 12 cung contents
  final String? tieuVan; // Minor fate content
  final String? daiVan; // Major fate content
  final String? loiKhuyen; // Advice content
  final bool? isPremium;
  final Map<String, dynamic>? inputSummary;
  final Map<String, dynamic>? horoscopeDetails;

  HoroscopeDetailData({
    this.imageUrl,
    this.lasoData,
    this.tongQuan,
    this.palaceContents,
    this.tieuVan,
    this.daiVan,
    this.loiKhuyen,
    this.isPremium,
    this.inputSummary,
    this.horoscopeDetails,
  });

  factory HoroscopeDetailData.fromJson(Map<String, dynamic> json) {
    Map<String, String>? palaceContents;
    String? tongQuanContent;
    String? tieuVanContent;
    String? daiVanContent;
    String? loiKhuyenContent;

    // Extract laso data (main horoscope structure)
    final Map<String, dynamic>? lasoData = json['laso'];

    // Extract content from different possible structures
    if (lasoData != null) {
      // Try to extract contents from laso data
      if (lasoData['api_response'] != null && lasoData['api_response']['data'] != null) {
        final responseData = lasoData['api_response']['data'] as Map<String, dynamic>;

        // Extract palace contents (12 cung)
        palaceContents = <String, String>{};
        final List<String> palaceNames = [
          'menh', 'phumo', 'phucduong', 'dientrang', 'quanthu', 'nole',
          'thienquy', 'tatu', 'taydu', 'taiduc', 'tutu', 'phumo'
        ];

        for (final palace in palaceNames) {
          if (responseData.containsKey(palace)) {
            palaceContents[palace] = responseData[palace]?.toString() ?? '';
          }
        }

        // Extract other contents
        tongQuanContent = responseData['tongquan']?.toString();
        tieuVanContent = responseData['tieu_van']?.toString() ?? responseData['tieuvan']?.toString();
        daiVanContent = responseData['dai_van']?.toString() ?? responseData['daivan']?.toString();
        loiKhuyenContent = responseData['loi_khuyen']?.toString() ?? responseData['loikhuyen']?.toString();
      }

      // Try extracting from generated_content if available
      if (lasoData['generated_content'] != null) {
        final generatedContent = lasoData['generated_content'] as Map<String, dynamic>;
        tongQuanContent ??= generatedContent['tongquan']?.toString();
        tieuVanContent ??= generatedContent['tieu_van']?.toString();
        daiVanContent ??= generatedContent['dai_van']?.toString();
        loiKhuyenContent ??= generatedContent['loi_khuyen']?.toString();
      }
    }

    // Extract image URL
    String? imageUrl = json['image_url'] ??
                      lasoData?['image_url'] ??
                      lasoData?['api_response']?['data']?['image_url'];

    return HoroscopeDetailData(
      imageUrl: imageUrl,
      lasoData: lasoData,
      tongQuan: tongQuanContent,
      palaceContents: palaceContents,
      tieuVan: tieuVanContent,
      daiVan: daiVanContent,
      loiKhuyen: loiKhuyenContent,
      isPremium: json['ispremium'],
      inputSummary: lasoData?['api_response']?['data']?['input_summary'],
      horoscopeDetails: lasoData?['api_response']?['data']?['laso_details'] ??
                       lasoData?['api_response']?['data']?['horoscope_details'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (imageUrl != null) 'image_url': imageUrl,
      if (lasoData != null) 'laso': lasoData,
      if (tongQuan != null) 'tongquan': tongQuan,
      if (palaceContents != null) 'palace_contents': palaceContents,
      if (tieuVan != null) 'tieu_van': tieuVan,
      if (daiVan != null) 'dai_van': daiVan,
      if (loiKhuyen != null) 'loi_khuyen': loiKhuyen,
      if (isPremium != null) 'ispremium': isPremium,
      if (inputSummary != null) 'input_summary': inputSummary,
      if (horoscopeDetails != null) 'horoscope_details': horoscopeDetails,
    };
  }
}

/// Model for saved horoscope item
class HoroscopeItem {
  final String hoTen;
  final String gioiTinh;
  final DateTime? ngaySinh;
  final DateTime? lunarBirthDate;
  final String gioSinh;
  final int namXem;
  final Map<String, dynamic>? data;
  final String createdAt;
  final String? localImagePath;
  final String? cachedImageUrl;
  final bool isPaid;
  final bool? isLunar;
  final int? lasoId; // ← Add laso_id field

  HoroscopeItem({
    required this.hoTen,
    required this.gioiTinh,
    this.ngaySinh,
    this.lunarBirthDate,
    required this.gioSinh,
    required this.namXem,
    this.data,
    required this.createdAt,
    this.localImagePath,
    this.cachedImageUrl,
    this.isPaid = false,
    this.isLunar,
    this.lasoId,
  });

  factory HoroscopeItem.fromJson(Map<String, dynamic> json) {
    return HoroscopeItem(
      hoTen: json['ho_ten'] ?? '',
      gioiTinh: json['gioi_tinh'] ?? '',
      ngaySinh: json['ngay_sinh'] != null
          ? (json['ngay_sinh'] is String
              ? DateTime.parse(json['ngay_sinh'])
              : json['ngay_sinh'] as DateTime)
          : null,
      lunarBirthDate: json['lunar_birth_date'] != null
          ? (json['lunar_birth_date'] is String
              ? DateTime.parse(json['lunar_birth_date'])
              : json['lunar_birth_date'] as DateTime)
          : null,
      gioSinh: json['gio_sinh'] ?? '',
      namXem: json['nam_xem'] ?? DateTime.now().year,
      data: json['data'],
      createdAt: json['created_at'] ?? DateTime.now().toIso8601String(),
      localImagePath: json['local_image_path'],
      cachedImageUrl: json['cached_image_url'],
      isPaid: json['is_paid'] ?? false,
      isLunar: json['is_lunar'],
      lasoId: json['laso_id'] is int ? json['laso_id'] : int.tryParse(json['laso_id']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ho_ten': hoTen,
      'gioi_tinh': gioiTinh,
      'ngay_sinh': ngaySinh?.toIso8601String(),
      if (lunarBirthDate != null) 'lunar_birth_date': lunarBirthDate!.toIso8601String(),
      'gio_sinh': gioSinh,
      'nam_xem': namXem,
      'data': data,
      'created_at': createdAt,
      if (localImagePath != null) 'local_image_path': localImagePath,
      if (cachedImageUrl != null) 'cached_image_url': cachedImageUrl,
      'is_paid': isPaid,
      if (isLunar != null) 'is_lunar': isLunar,
      if (lasoId != null) 'laso_id': lasoId,
    };
  }

  HoroscopeItem copyWith({
    String? hoTen,
    String? gioiTinh,
    DateTime? ngaySinh,
    DateTime? lunarBirthDate,
    String? gioSinh,
    int? namXem,
    Map<String, dynamic>? data,
    String? createdAt,
    String? localImagePath,
    String? cachedImageUrl,
    bool? isPaid,
    bool? isLunar,
    int? lasoId,
  }) {
    return HoroscopeItem(
      hoTen: hoTen ?? this.hoTen,
      gioiTinh: gioiTinh ?? this.gioiTinh,
      ngaySinh: ngaySinh ?? this.ngaySinh,
      lunarBirthDate: lunarBirthDate ?? this.lunarBirthDate,
      gioSinh: gioSinh ?? this.gioSinh,
      namXem: namXem ?? this.namXem,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
      localImagePath: localImagePath ?? this.localImagePath,
      cachedImageUrl: cachedImageUrl ?? this.cachedImageUrl,
      isPaid: isPaid ?? this.isPaid,
      isLunar: isLunar ?? this.isLunar,
      lasoId: lasoId ?? this.lasoId,
    );
  }
}