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