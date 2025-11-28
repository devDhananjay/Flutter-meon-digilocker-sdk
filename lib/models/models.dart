/// Meon DigiLocker SDK Models
/// Contains all the data models used in the SDK

/// Parameters for getting access token
class GetAccessTokenParams {
  final String companyName;
  final String secretToken;

  GetAccessTokenParams({
    required this.companyName,
    required this.secretToken,
  });

  Map<String, dynamic> toJson() => {
    'company_name': companyName,
    'secret_token': secretToken,
  };
}

/// Response for access token API
class GetAccessTokenResponse {
  final String clientToken;
  final String state;
  final bool status;

  GetAccessTokenResponse({
    required this.clientToken,
    required this.state,
    required this.status,
  });

  factory GetAccessTokenResponse.fromJson(Map<String, dynamic> json) {
    return GetAccessTokenResponse(
      clientToken: json['client_token'] ?? '',
      state: json['state'] ?? '',
      status: json['status'] ?? false,
    );
  }
}

/// Document field definition
class DocumentField {
  final String? example;
  final String label;
  final String paramname;
  final dynamic valuelist; // Can be String, List<String>, or null

  DocumentField({
    this.example,
    required this.label,
    required this.paramname,
    this.valuelist,
  });

  factory DocumentField.fromJson(Map<String, dynamic> json) {
    return DocumentField(
      example: json['example'],
      label: json['label'] ?? '',
      paramname: json['paramname'] ?? '',
      valuelist: json['valuelist'],
    );
  }

  Map<String, dynamic> toJson() => {
    if (example != null) 'example': example,
    'label': label,
    'paramname': paramname,
    if (valuelist != null) 'valuelist': valuelist,
  };
}

/// Legacy document interface (not used in new flow)
class Document {
  final String description;
  final String doctype;
  final String logo;

  Document({
    required this.description,
    required this.doctype,
    required this.logo,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      description: json['description'] ?? '',
      doctype: json['doctype'] ?? '',
      logo: json['logo'] ?? '',
    );
  }
}

/// New document info interface for search API
class DocumentInfo {
  final String description;
  final String doctype;
  final String logo;
  final List<DocumentField> requiredParameters;

  DocumentInfo({
    required this.description,
    required this.doctype,
    required this.logo,
    required this.requiredParameters,
  });

  factory DocumentInfo.fromJson(Map<String, dynamic> json) {
    return DocumentInfo(
      description: json['description'] ?? '',
      doctype: json['doctype'] ?? '',
      logo: json['logo'] ?? '',
      requiredParameters: (json['required_parameters'] as List<dynamic>?)
          ?.map((param) => DocumentField.fromJson(param))
          .toList() ?? [],
    );
  }
}

/// Issuer details
class IssuerDetail {
  final List<DocumentInfo> documentsInfo;
  final String issuerid;
  final String name;
  final String orgid;

  IssuerDetail({
    required this.documentsInfo,
    required this.issuerid,
    required this.name,
    required this.orgid,
  });

  factory IssuerDetail.fromJson(Map<String, dynamic> json) {
    return IssuerDetail(
      documentsInfo: (json['documents_info'] as List<dynamic>?)
          ?.map((doc) => DocumentInfo.fromJson(doc))
          .toList() ?? [],
      issuerid: json['issuerid'] ?? '',
      name: json['name'] ?? '',
      orgid: json['orgid'] ?? '',
    );
  }
}

/// Parameters for getting list of issuers
class GetListOfIssuersInDetailParams {
  final String clientToken;
  final String state;
  final int? page;
  final bool? allData;
  final String? search;

  GetListOfIssuersInDetailParams({
    required this.clientToken,
    required this.state,
    this.page = 1,
    this.allData = false,
    this.search = '',
  });

  Map<String, dynamic> toJson() => {
    'client_token': clientToken,
    'state': state,
    if (page != null) 'page': page,
    if (allData != null) 'all_data': allData,
    if (search != null && search!.isNotEmpty) 'search': search,
  };
}

/// Response for list of issuers API
class GetListOfIssuersInDetailResponse {
  final int count;
  final int currentPage;
  final int perPage;
  final List<IssuerDetail> results;
  final int totalPages;

  GetListOfIssuersInDetailResponse({
    required this.count,
    required this.currentPage,
    required this.perPage,
    required this.results,
    required this.totalPages,
  });

  factory GetListOfIssuersInDetailResponse.fromJson(Map<String, dynamic> json) {
    return GetListOfIssuersInDetailResponse(
      count: json['count'] ?? 0,
      currentPage: json['current_page'] ?? 1,
      perPage: json['per_page'] ?? 10,
      results: (json['results'] as List<dynamic>?)
          ?.map((issuer) => IssuerDetail.fromJson(issuer))
          .toList() ?? [],
      totalPages: json['total_pages'] ?? 0,
    );
  }
}

/// Parameters for generating DigiLocker URL
class GenerateDigiUrlParams {
  final String clientToken;
  final String redirectUrl;
  final String companyName;
  final String? documents;
  final String? panName;
  final String? panNo;
  final List<Map<String, dynamic>>? otherDocuments;

  GenerateDigiUrlParams({
    required this.clientToken,
    required this.redirectUrl,
    required this.companyName,
    this.documents = 'aadhaar,pan',
    this.panName,
    this.panNo,
    this.otherDocuments,
  });

  Map<String, dynamic> toJson() => {
    'client_token': clientToken,
    'redirect_url': redirectUrl,
    'company_name': companyName,
    'documents': documents,
    if (panName != null && panName!.isNotEmpty) 'pan_name': panName,
    if (panNo != null && panNo!.isNotEmpty) 'pan_no': panNo,
    if (otherDocuments != null && otherDocuments!.isNotEmpty) 'other_documents': otherDocuments,
  };
}

/// Response for generate DigiLocker URL API
class GenerateDigiUrlResponse {
  final int code;
  final String msg;
  final String status;
  final bool success;
  final String url;

  GenerateDigiUrlResponse({
    required this.code,
    required this.msg,
    required this.status,
    required this.success,
    required this.url,
  });

  factory GenerateDigiUrlResponse.fromJson(Map<String, dynamic> json) {
    return GenerateDigiUrlResponse(
      code: json['code'] ?? 0,
      msg: json['msg'] ?? '',
      status: json['status'] ?? '',
      success: json['success'] ?? false,
      url: json['url'] ?? '',
    );
  }
}

/// Parameters for sending entire data
class SendEntireDataParams {
  final String clientToken;
  final String state;
  final bool status;

  SendEntireDataParams({
    required this.clientToken,
    required this.state,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
    'client_token': clientToken,
    'state': state,
    'status': status,
  };
}

/// Response data for send entire data API
class SendEntireDataResponseData {
  final String? aadharAddress;
  final String? aadharFilename;
  final String? aadharImgFilename;
  final String? aadharNo;
  final String? aadharXml;
  final String? adharimg;
  final String? country;
  final String? dateTime;
  final String? dist;
  final String? dob;
  final String? fathername;
  final String? gender;
  final String? house;
  final String? locality;
  final String? name;
  final String? nameOnPan;
  final Map<String, dynamic>? otherDocumentsFiles;
  final String? panImagePath;
  final String? panNumber;
  final String? pincode;
  final String? state;
  final String? stateField;

  SendEntireDataResponseData({
    this.aadharAddress,
    this.aadharFilename,
    this.aadharImgFilename,
    this.aadharNo,
    this.aadharXml,
    this.adharimg,
    this.country,
    this.dateTime,
    this.dist,
    this.dob,
    this.fathername,
    this.gender,
    this.house,
    this.locality,
    this.name,
    this.nameOnPan,
    this.otherDocumentsFiles,
    this.panImagePath,
    this.panNumber,
    this.pincode,
    this.state,
    this.stateField,
  });

  factory SendEntireDataResponseData.fromJson(Map<String, dynamic> json) {
    return SendEntireDataResponseData(
      aadharAddress: json['aadhar_address'],
      aadharFilename: json['aadhar_filename'],
      aadharImgFilename: json['aadhar_img_filename'],
      aadharNo: json['aadhar_no'],
      aadharXml: json['aadhar_xml'],
      adharimg: json['adharimg'],
      country: json['country'],
      dateTime: json['date_time'],
      dist: json['dist'],
      dob: json['dob'],
      fathername: json['fathername'],
      gender: json['gender'],
      house: json['house'],
      locality: json['locality'],
      name: json['name'],
      nameOnPan: json['name_on_pan'],
      otherDocumentsFiles: json['other_documents_files'] is Map
          ? Map<String, dynamic>.from(json['other_documents_files'])
          : null,
      panImagePath: json['pan_image_path'],
      panNumber: json['pan_number'],
      pincode: json['pincode'],
      state: json['state'],
      stateField: json['state'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'aadhar_address': aadharAddress,
      'aadhar_filename': aadharFilename,
      'aadhar_img_filename': aadharImgFilename,
      'aadhar_no': aadharNo,
      'aadhar_xml': aadharXml,
      'adharimg': adharimg,
      'country': country,
      'date_time': dateTime,
      'dist': dist,
      'dob': dob,
      'fathername': fathername,
      'gender': gender,
      'house': house,
      'locality': locality,
      'name': name,
      'name_on_pan': nameOnPan,
      'other_documents_files': otherDocumentsFiles,
      'pan_image_path': panImagePath,
      'pan_number': panNumber,
      'pincode': pincode,
      'state': state,
      'state_field': stateField,
    };
  }
}

/// Response for send entire data API
class SendEntireDataResponse {
  final int code;
  final SendEntireDataResponseData data;
  final String msg;
  final String status;
  final bool success;

  SendEntireDataResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.status,
    required this.success,
  });

  factory SendEntireDataResponse.fromJson(Map<String, dynamic> json) {
    return SendEntireDataResponse(
      code: json['code'] ?? 0,
      data: SendEntireDataResponseData.fromJson(json['data'] ?? {}),
      msg: json['msg'] ?? '',
      status: json['status'] ?? '',
      success: json['success'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'data': data.toJson(),
      'msg': msg,
      'status': status,
      'success': success,
    };
  }
}
