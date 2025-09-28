import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart' as getx;
import 'package:invite_app/models/init_data_model.dart';
import 'package:invite_app/models/user_private_invitation_model.dart';
import 'package:invite_app/utils/constants.dart';
import 'package:invite_app/view/dialogs/message_dialog.dart';
import '../models/api_response.dart';
import '../models/history_item_model.dart';
import '../models/invitation_item_model.dart';
import '../models/notification_model.dart';
import '../models/payment_response.dart';
import '../models/privacy_policy_model.dart';
import '../models/user.dart';
import '../models/user_invitation_model.dart';
import './get_storage.dart';

import '../models/partner_hall.dart';

class ApiServices {
  final String? _baseUrl = dotenv.env['API_URL'];
  late final Dio dio;
  late final GetStorageUtil _getStorageUtil;

  ApiServices() {
    dio = Dio();
    _getStorageUtil = GetStorageUtil();
  }

  Future<ApiResponse> login({String? mobile}) async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('login api');
      print('login $mobile');
      response = await dio.postUri(Uri.parse('${_baseUrl}login'), data: {
        'phone': mobile,
      });
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = response.data['data']['otp'];
        print(apiResponse.data);
      } else if (response.statusCode == 422) {
        apiResponse.message = response.data['message']['phone'][0];
      }
    } on DioException catch (e) {
      print(e);
      print('DioException');
      if (e.response?.statusCode == 422) {
        apiResponse = ApiResponse(
            code: 422, message: e.response?.data['message']['phone'][0]);
        return apiResponse;
      }
      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> verifyOtp({String? mobile, String? otp}) async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('create-token api');
      response = await dio.postUri(Uri.parse('${_baseUrl}create-token'), data: {
        'phone': mobile,
        'otp': otp,
        'fcm_token': _getStorageUtil.getFcmToken(),
      });
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = response.data['data'];
      }
    } on DioException catch (e) {
      print(e);
      print('DioException');
      print(e.response?.data ?? '');
      if (e.response?.statusCode == 422) {
        apiResponse = ApiResponse(code: 422);
        return apiResponse;
      }
      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> register(
      {String? mobile, String? email, String? name}) async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('register api');
      print('$mobile $email $name');
      response = await dio.postUri(Uri.parse('${_baseUrl}register'), data: {
        'phone': mobile,
        'email': email,
        'name': name,
      });
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = response.data['data']['otp'];
        print(apiResponse.data);
      }
    } on DioException catch (e) {
      print(e);
      print('DioException');
      print(e.response?.data);
      if (e.response?.statusCode == 422) {
        apiResponse = ApiResponse(code: 422, message: '');
        (e.response?.data['message'] as Map<String, dynamic>)
            .forEach((key, value) {
          apiResponse.message = apiResponse.message! + '\n${key} :';
          (value as List).forEach((element) {
            apiResponse.message = apiResponse.message! + '${element}\n';
          });
        });
        return apiResponse;
      }
      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> resendOtp({
    String? mobile,
  }) async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('resend otp api');
      response = await dio.postUri(Uri.parse('${_baseUrl}resend-otp'), data: {
        'phone': mobile,
      });
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = response.data['data']['otp'];
      }
    } on DioException catch (e) {
      print(e);
      print('DioException');
      if (e.response?.statusCode == 422) {
        apiResponse = ApiResponse(code: 422, message: '');
        (e.response?.data['message'] as Map<String, dynamic>)
            .forEach((key, value) {
          apiResponse.message = apiResponse.message! + '\n${key} :';
          (value as List).forEach((element) {
            apiResponse.message = apiResponse.message! + '${element}\n';
          });
        });
        return apiResponse;
      }
      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> logout() async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('logout api');
      response = await dio.postUri(
        Uri.parse('${_baseUrl}profiles/logout'),
        options: Options(
          headers: {
            'Authorization':
                "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
          },
        ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        //apiResponse.data=response.data['data']['otp'];
        print(apiResponse.data);
      }
    } on DioException catch (e) {
      print(e);
      print('DioException');
      if (e.response?.statusCode == 401) {
        apiResponse =
            ApiResponse(code: 422, message: e.response?.data['message']);
        return apiResponse;
      }
      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> deleteAccount() async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('logout api');
      response = await dio.deleteUri(
        Uri.parse('${_baseUrl}profiles/delete'),
        options: Options(
          headers: {
            'Authorization':
                "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
          },
        ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        //apiResponse.data=response.data['data']['otp'];
        print(apiResponse.data);
      }
    } on DioException catch (e) {
      print(e);
      print('DioException');

      apiResponse =
          ApiResponse(code: 422, message: e.response?.data['message']);
      return apiResponse;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> updateProfile(
      {String? mobile, String? email, String? name}) async {
    late ApiResponse apiResponse;
    Response? response;
    print('phone $mobile');
    print('name $name');
    print('email $email');
    try {
      print('update api');
      response = await dio.postUri(
        Uri.parse('${_baseUrl}profiles/update'),
        data: {
          'phone': mobile,
          'email': email,
          'name': name,
        },
        options: Options(
          headers: {
            'Authorization':
                "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
          },
        ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        //apiResponse.data=response.data['data']['otp'];
        print(apiResponse.data);
      }
    } on DioException catch (e) {
      print(e);
      print('DioException');
      print(e.response?.data ?? '');

      if (e.response?.statusCode == 422) {
        apiResponse = ApiResponse(code: 422, message: '');
        (e.response?.data['errors'] as Map<String, dynamic>)
            .forEach((key, value) {
          apiResponse.message = apiResponse.message! + '\n${key} :';
          (value as List).forEach((element) {
            apiResponse.message = apiResponse.message! + '${element}\n';
          });
        });
        return apiResponse;
      }

      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> completeProfile({String? email, String? name}) async {
    late ApiResponse apiResponse;
    Response? response;
    print('name $name');
    print('email $email');
    try {
      print('update api');
      response = await dio.postUri(
        Uri.parse('${_baseUrl}profiles/user-verified'),
        data: {
          'email': email,
          'name': name,
        },
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization':
                "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
          },
        ),
      );
      print(response.data);
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = User.fromJson(response.data['data']);
        print(apiResponse.data);
      }
    } on DioException catch (e) {
      print(e);
      print('DioException');
      print(e.response?.data ?? '');

      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> updateBankAccount({String? iban, String? name}) async {
    late ApiResponse apiResponse;
    Response? response;
    print('name $name');
    print('email $iban');
    try {
      print('updateBankAccount api');
      response = await dio.postUri(
        Uri.parse('${_baseUrl}profiles/update-bank'),
        data: {
          'bank_name': name,
          'iban': iban,
        },
        options: Options(
          headers: {
            'Authorization':
                "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
          },
        ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        //apiResponse.data=response.data['data']['otp'];
        print(apiResponse.data);
      }
    } on DioException catch (e) {
      print(e);
      print('DioException');
      print(e.response?.data ?? '');

      if (e.response?.statusCode == 422) {
        apiResponse = ApiResponse(code: 422, message: '');
        (e.response?.data['errors'] as Map<String, dynamic>)
            .forEach((key, value) {
          apiResponse.message = apiResponse.message! + '\n${key} :';
          (value as List).forEach((element) {
            apiResponse.message = apiResponse.message! + '${element}\n';
          });
        });
        return apiResponse;
      }

      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> getHalls() async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('getHalls api');
      response = await dio.getUri(
        Uri.parse('${_baseUrl}halls'),
        options: Options(
          headers: {
            'lat': userLat,
            'lng': userLng,
          },
        ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = List<PartnerHall>.from(
            response.data['data'].map((x) => PartnerHall.fromJson(x)));
        print(apiResponse.data);
      }
    } on DioException catch (e) {
      print(e);
      print('DioException');
      if (e.response?.statusCode == 401) {
        apiResponse =
            ApiResponse(code: 422, message: e.response?.data['message']);
        return apiResponse;
      }
      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> getHallById(int id) async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('getHalls by id api');
      response = await dio.getUri(
        Uri.parse('${_baseUrl}halls/$id'),
        options: Options(
          headers: {
            'lat': userLat,
            'lng': userLng,
          },
        ),
        // options: Options(
        //   headers: {
        //     'Authorization':
        //         "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
        //   },
        // ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = PartnerHall.fromJson(response.data['data']);
        print(apiResponse.data);
      }
    } on DioException catch (e) {
      print(e);
      print('DioException');
      if (e.response?.statusCode == 401) {
        apiResponse =
            ApiResponse(code: 422, message: e.response?.data['message']);
        return apiResponse;
      }
      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> getInvitations() async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('getInvitations api');
      response = await dio.getUri(
        Uri.parse('${_baseUrl}invitations'),
        options: Options(
            // headers: {
            //   'Authorization':
            //       "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
            // },
            ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = List<InvitationItemModel>.from(
            response.data['data'].map((x) => InvitationItemModel.fromJson(x)));
        print(apiResponse.data);
      }
    } on DioException catch (e) {
      print(e);
      print('DioException');
      if (e.response?.statusCode == 401) {
        apiResponse =
            ApiResponse(code: 422, message: e.response?.data['message']);
        return apiResponse;
      }
      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> getOpeningInvitations() async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('getOpeningInvitations api');
      response = await dio.getUri(
        Uri.parse('${_baseUrl}invitations-opening'),
        options: Options(
            // headers: {
            //   'Authorization':
            //       "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
            // },
            ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = List<InvitationItemModel>.from(
            response.data['data'].map((x) => InvitationItemModel.fromJson(x)));
        print(apiResponse.data);
      }
    } on DioException catch (e) {
      print(e);
      print('DioException');
      if (e.response?.statusCode == 401) {
        apiResponse =
            ApiResponse(code: 422, message: e.response?.data['message']);
        return apiResponse;
      }
      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> getInitData() async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      response = await dio.getUri(
        Uri.parse('${_baseUrl}app-init-login'),
        options: Options(
          headers: {},
        ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data =
            InitDataModel.fromJson(response.data['data']['original']);
      }
    } on DioException catch (e) {
      apiResponse = ApiResponse(code: 200, data: InitDataModel(authMode: 0));
    } on Exception catch (e) {
      apiResponse = ApiResponse(code: 200, data: InitDataModel(authMode: 0));
    }
    return apiResponse;
  }

  Future<ApiResponse> getPrivateInvitations() async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      response = await dio.getUri(
        Uri.parse('${_baseUrl}invitations/private/index'),
        options: Options(
          headers: {
            'Authorization': "Bearer ${_getStorageUtil.getUser().token}",
          },
        ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = List<InvitationItemModel>.from(
            response.data['data'].map((x) => InvitationItemModel.fromJson(x)));
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        apiResponse =
            ApiResponse(code: 422, message: e.response?.data['message']);
        return apiResponse;
      }
      rethrow;
    } on Exception catch (e) {
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> getUserPrivateInvitations() async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      response = await dio.getUri(
        Uri.parse('${_baseUrl}user-invitations/private'),
        options: Options(
          headers: {
            'Authorization': "Bearer ${_getStorageUtil.getUser().token}",
          },
        ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = List<UserPrivateInvitationModel>.from(response
            .data['data']
            .map((x) => UserPrivateInvitationModel.fromJson(x)));
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        apiResponse =
            ApiResponse(code: 422, message: e.response?.data['message']);
        return apiResponse;
      }
      rethrow;
    } on Exception catch (e) {
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> initializeInvitation(
      {required MultipartFile image, required String id}) async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('create invitation ${_baseUrl}user-invitations');
      print('token ${_getStorageUtil.getUser().token}');
      response = await dio.postUri(
        Uri.parse('${_baseUrl}user-invitations'),
        data: FormData.fromMap({
          'image': image,
          'invitation_id': id,
        }),
        options: Options(
          headers: {
            'Authorization':
                "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
            'Content-Type': "multipart/form-data",
          },
        ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = UserInvitation.fromJson(response.data['data']);
      }
    } on DioException catch (e) {
      log("Error Response Code: ${e.response?.statusCode}");
      log("Error Response Body: ${e.response?.data}");
      //TODO: Remove in Production
      getx.Get.dialog(
        MessageDialog(
          title: '${e.response?.statusCode}',
          message: '${e.response?.data}',
        ),
      );
      if (e.response?.statusCode == 401) {
        apiResponse =
            ApiResponse(code: 422, message: e.response?.data['message']);
        return apiResponse;
      }
      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> initializePrivatePayment(
      Map<String, dynamic> data) async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      response = await dio.postUri(
        Uri.parse('${_baseUrl}user-invitations/payment-private'),
        data: FormData.fromMap(data),
        options: Options(
          headers: {
            'Authorization': "Bearer ${_getStorageUtil.getUser().token}",
            'Content-Type': "multipart/form-data",
            'Accept': 'application/json',
          },
        ),
      );

      apiResponse = ApiResponse(code: response.statusCode);
      if (response.statusCode == 200) {}
    } on DioException catch (e) {
      //TODO: Remove in Production
      getx.Get.dialog(
        MessageDialog(
          title: '${e.response?.statusCode}',
          message: '${e.response?.data}',
        ),
      );
      FirebaseCrashlytics.instance
          .recordError(e.response?.data, StackTrace.current, fatal: true);
      if (e.response?.statusCode == 401) {
        apiResponse =
            ApiResponse(code: 422, message: e.response?.data['message']);

        return apiResponse;
      }
      rethrow;
    } on Exception catch (e) {
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> initializePayment(Map<String, dynamic> data) async {
    log("initializePayment: $data");
    late ApiResponse apiResponse;
    Response? response;
    try {
      // FirebaseCrashlytics.instance
      //     .recordError(data, StackTrace.current, fatal: true);

      response = await dio.postUri(
        Uri.parse('${_baseUrl}user-invitations/payment'),
        data: FormData.fromMap(data),
        options: Options(
          headers: {
            'Authorization':
                //     "Bearer eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJodHRwOi8vMTI3LjAuMC4xOjgwMDAvYXBpL3YxL2NyZWF0ZS10b2tlbiIsImlhdCI6MTcyMjA4MTM1MCwibmJmIjoxNzIyMDgxMzUwLCJqdGkiOiI4Um1hWnpJN0xRN2pJT0V6Iiwic3ViIjoiMiIsInBydiI6IjIzYmQ1Yzg5NDlmNjAwYWRiMzllNzAxYzQwMDg3MmRiN2E1OTc2ZjcifQ.JwLq4vznmZl03n2CMHK7dVb6jBiHUFRn9k9BFXRUbWo",
                "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
            'Content-Type': "multipart/form-data",
            'Accept': 'application/json',
          },
        ),
      );
      // FirebaseCrashlytics.instance
      //     .recordError(response.data, StackTrace.current, fatal: true);

      apiResponse = ApiResponse(code: response.statusCode);
      log("Response Code: ${response.statusCode}");
      log("Response Body: ${response.data}");
      if (response.statusCode == 200) {
        // apiResponse.message = response.data['message'];
        apiResponse.data = PaymentResponse.fromJson(response.data);
      }
    } on DioException catch (e) {
      log("Error Response Code: ${e.response?.statusCode}");
      log("Error Response Body: ${e.response?.data}");
      //TODO: Remove in Production
      getx.Get.dialog(
        MessageDialog(
          title: '${e.response?.statusCode}',
          message: '${e.response?.data}',
        ),
      );
      FirebaseCrashlytics.instance
          .recordError(e.response?.data, StackTrace.current, fatal: true);
      if (e.response?.statusCode == 401) {
        apiResponse =
            ApiResponse(code: 422, message: e.response?.data['message']);

        return apiResponse;
      }
      rethrow;
    } on Exception catch (e) {
      print(e);

      rethrow;
    }
    return apiResponse;
  }

  // Future<ApiResponse> initializePayment(Map<String, dynamic> val) async {
  //   late ApiResponse apiResponse;
  //   Response? response;
  //   try {
  //     response = await dio.postUri(
  //       Uri.parse('${_baseUrl}user-invitations/payment'),
  //       data: FormData.fromMap(val),
  //       options: Options(
  //         headers: {
  //           'Authorization':
  //               "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
  //           'Content-Type': "multipart/form-data",
  //           'Accept': 'application/json',
  //         },
  //       ),
  //     );
  //     apiResponse = ApiResponse(code: response.statusCode);
  //     if (response.statusCode == 200) {
  //       apiResponse.message = response.data['message'];
  //       apiResponse.data = PaymentResponse.fromJson(response.data);
  //     }
  //   } on DioException catch (e) {
  //     FirebaseCrashlytics.instance
  //         .recordError(e.response?.data, StackTrace.current, fatal: true);
  //     if (e.response?.statusCode == 401) {
  //       apiResponse =
  //           ApiResponse(code: 422, message: e.response?.data['message']);
  //       return apiResponse;
  //     }
  //     rethrow;
  //   } on Exception catch (e) {
  //     rethrow;
  //   }
  //   return apiResponse;
  // }

  Future<ApiResponse> createInvitation(
      String id, Map<String, dynamic> data) async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      // FirebaseCrashlytics.instance
      //     .recordError(data, StackTrace.current, fatal: true);
      response = await dio.postUri(
        Uri.parse('${_baseUrl}user-invitation/$id/invite-users'),
        data: FormData.fromMap(data),
        options: Options(
          headers: {
            'Authorization':
                "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
            'Content-Type': "multipart/form-data",
          },
        ),
      );
      // FirebaseCrashlytics.instance
      //     .recordError(response.data, StackTrace.current, fatal: true);

      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      print(response.data);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = response.data['data'];
        print(apiResponse.data);
      }
    } on DioException catch (e) {
      log("Error Response Code: ${e.response?.statusCode}");
      log("Error Response Body: ${e.response?.data}");
      //TODO: Remove in Production
      getx.Get.dialog(
        MessageDialog(
          title: '${e.response?.statusCode}',
          message: '${e.response?.data}',
        ),
      );
      FirebaseCrashlytics.instance
          .recordError(e.response?.data, StackTrace.current, fatal: true);

      rethrow;
    } on Exception catch (e) {
      print(e);
      FirebaseCrashlytics.instance
          .recordError(e, StackTrace.current, fatal: true);

      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> createPrivateInviations(
      String id, Map<String, dynamic> data) async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      FirebaseCrashlytics.instance
          .recordError(data, StackTrace.current, fatal: true);

      response = await dio.postUri(
        Uri.parse('${_baseUrl}user-invitation/$id/invite-users-private'),
        data: FormData.fromMap(data),
        options: Options(
          headers: {
            'Authorization': "Bearer ${_getStorageUtil.getUser().token}",
            'Content-Type': "multipart/form-data",
            'Accept': 'application/json',
          },
        ),
      );

      apiResponse = ApiResponse(code: response.statusCode);

      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = response.data['data'];
      }
    } on DioException catch (e) {
      getx.Get.dialog(
        MessageDialog(
          title: '${e.response?.statusCode}',
          message: '${e.response?.data}',
        ),
      );
      rethrow;
    } on Exception catch (e) {
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> submitPayment(
      {required String id,
      required String paymentId,
      required num value}) async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print(
          'create invitation ${_baseUrl}user-invitations/$id/success-payment');
      print('token ${_getStorageUtil.getUser().token}');
      response = await dio.postUri(
        Uri.parse('${_baseUrl}user-invitations/$id/success-payment'),
        data: FormData.fromMap({
          'id_payment': paymentId,
          'value': value,
        }),
        options: Options(
          headers: {
            'Authorization':
                "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
            'Content-Type': "multipart/form-data",
          },
        ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      print(response.data);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = response.data['data'];
        print(apiResponse.data);
      }
    } on DioException catch (e) {
      log("Error Response Code: ${e.response?.statusCode}");
      log("Error Response Body: ${e.response?.data}");
      //TODO: Remove in Production
      getx.Get.dialog(
        MessageDialog(
          title: '${e.response?.statusCode} ',
          message: '${e.response?.data}',
        ),
      );
      // if(e.response?.statusCode==401){
      //   apiResponse=ApiResponse(code: 422 ,message:e.response?.data['message']);
      //   return apiResponse;
      //
      // }
      rethrow;
    } on Exception catch (e) {
      print(e);

      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> getUserInvitations() async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      response = await dio.getUri(
        Uri.parse('${_baseUrl}user-invitations'),
        options: Options(
          headers: {
            'Authorization':
                "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
          },
        ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = List<UserInvitation>.from(
            response.data['data'].map((x) => UserInvitation.fromJson(x)));
      }
    } on DioException catch (e) {
      print(e);
      print('DioException');
      // if(e.response?.statusCode==401){
      //   apiResponse=ApiResponse(code: 401 ,message:e.response?.data['message']);
      //   return apiResponse;
      //
      // }
      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> showInvitation(String id) async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('user-invitations api');
      response = await dio.getUri(
        Uri.parse('${_baseUrl}user-invitations/$id'),
        options: Options(
          headers: {
            'Authorization':
                "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
          },
        ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = UserInvitation.fromJson(response.data['data']);
        print(apiResponse.data);
      }
    } on DioException catch (e) {
      print(e);
      print('DioException');
      print(e.response?.data ?? '');
      // if(e.response!.statusCode!>=300&&e.response!.statusCode!<500){
      //   apiResponse=ApiResponse(code: e.response!.statusCode ,message:e.response?.data['message']);
      //   return apiResponse;
      //
      // }
      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> scanQr({int? id, String? code}) async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('scanQr api');
      print('code $code ');
      print('${_baseUrl}user-invitation/$id/scan-qr');
      response =
          await dio.postUri(Uri.parse('${_baseUrl}user-invitation/$id/scan-qr'),
              options: Options(
                headers: {
                  'Authorization':
                      "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
                },
              ),
              data: {
            'code': code,
          });
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      print(response.data['message']);

      apiResponse.message = response.data['message'];
      // apiResponse.data=response.data['data']['otp'];
      // print(apiResponse.data);
    } on DioException catch (e) {
      print(e);
      print('DioException');
      print(e.response?.data['message']);

      if (e.response?.statusCode == 403) {
        apiResponse =
            ApiResponse(code: 403, message: e.response?.data['message']);
        return apiResponse;
      }
      rethrow;
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> getUserNotifications() async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('user-notifications api');
      response = await dio.getUri(
        Uri.parse('${_baseUrl}notifications'),
        options: Options(
          headers: {
            'Authorization':
                "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
          },
        ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = List<UserNotificationModel>.from(response
            .data['data']
            .map((x) => UserNotificationModel.fromJson(x)));
        print(apiResponse.data);
      }
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> markNotificationAsRead({
    required String id,
  }) async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('markNotificationAsRead api');
      response =
          await dio.postUri(Uri.parse('${_baseUrl}notifications/mark-as-read'),
              options: Options(
                headers: {
                  'Authorization':
                      "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
                },
              ),
              data: {
            'notification_id': id,
          });
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      print(response.data);
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> getPrivacyPolicy() async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('getHalls by id api');
      response = await dio.getUri(
        Uri.parse('${_baseUrl}privacy-policy'),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = PrivacyPolicy.fromJson(response.data['data']);
        print(apiResponse.data);
      }
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> getMarketerHistory() async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      print('marketeers/withdrawals api');
      response = await dio.getUri(
        Uri.parse('${_baseUrl}marketeers/withdrawals'),
        options: Options(
          headers: {
            'Authorization':
                "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
          },
        ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      print(response.statusCode);
      print(response.data);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = List<HistoryItem>.from(
            response.data['data'].map((x) => HistoryItem.fromJson(x)));
        print(apiResponse.data);
      }
    } on Exception catch (e) {
      print(e);
      rethrow;
    }
    return apiResponse;
  }

  Future<ApiResponse> onPaymentCompleted(Map<String, dynamic> data) async {
    late ApiResponse apiResponse;
    Response? response;
    try {
      response = await dio.postUri(
        Uri.parse('${_baseUrl}user-invitations/returnAction'),
        data: data,
        options: Options(
          headers: {
            'Authorization':
                "Bearer ${_getStorageUtil.getUser().token}", // Set the content-length.
          },
        ),
      );
      apiResponse = ApiResponse(code: response.statusCode);
      if (response.statusCode == 200) {
        apiResponse.message = response.data['message'];
        apiResponse.data = response.data['data'];
      }
    } on DioException catch (e) {
      // getx.Get.dialog(MessageDialog(message: '${e.response?.data}'));
      FirebaseCrashlytics.instance
          .recordError(e.response?.data, StackTrace.current, fatal: true);

      rethrow;
    } on Exception catch (e) {
      FirebaseCrashlytics.instance
          .recordError(e, StackTrace.current, fatal: true);
      rethrow;
    }
    return apiResponse;
  }
}
