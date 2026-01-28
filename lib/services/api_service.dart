// lib/services/api_service.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../providers/auth_provider.dart';
import 'package:path/path.dart' as p;

// ✅ Modelo para el formato de respuesta de tu API
class ApiResponse<T> {
  final String description;
  final T? data;
  final ApiError? error;
  final int? statusCode;

  ApiResponse._({
    required this.description,
    this.data,
    this.error,
    this.statusCode,
  });

  bool get isSuccess => error == null;
  bool get hasError => error != null;

  factory ApiResponse.success({
    required String description,
    T? data,
    int? statusCode,
  }) {
    return ApiResponse._(
      description: description,
      data: data,
      statusCode: statusCode,
    );
  }

  factory ApiResponse.error({
    required String description,
    required ApiError error,
    int? statusCode,
  }) {
    return ApiResponse._(
      description: description,
      error: error,
      statusCode: statusCode,
    );
  }

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
    int statusCode,
  ) {
    debugPrint("ApiResponse json: $json");
    debugPrint("ApiResponse statusCode: $statusCode");

    final bool isHttpSuccess = statusCode >= 200 && statusCode < 300;
    // Si success no está presente, considerar como true si el status HTTP es exitoso
    final bool isApiSuccess = json['success'] ?? isHttpSuccess;

    ApiError? apiError;
    T? data;
    String description;

    if (isHttpSuccess && isApiSuccess) {
      // ÉXITO
      description = (json['description'] as String?) ??
          json['message'] ??
          'Operación exitosa';

      data = json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?;
      apiError = null;
    } else {
      // ERROR
      data = null;
      apiError = ApiError.fromJson(json);
      description = apiError.title;
    }

    return ApiResponse._(
      description: description,
      data: data,
      error: apiError,
      statusCode: statusCode,
    );
  }
}

// ✅ Modelo para errores
class ApiError {
  final String code;
  final String title;
  final Map<String, List<String>> validationErrors;

  ApiError({
    required this.code,
    required this.title,
    required this.validationErrors,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) {
    final Map<String, List<String>> errors = {};

    // Manejo del formato antiguo (description como Map)
    if (json['description'] != null && json['description'] is Map) {
      final descriptionMap = json['description'] as Map<String, dynamic>;

      descriptionMap.forEach((key, value) {
        if (value is List) {
          errors[key] = value.map((e) => e.toString()).toList();
        }
      });
    }

    // Manejo del formato nuevo (error como List)
    if (json['error'] != null && json['error'] is List) {
      final errorList = json['error'] as List<dynamic>;

      for (var errorItem in errorList) {
        if (errorItem is Map<String, dynamic>) {
          final field = errorItem['field'] as String?;
          final description = errorItem['description'] as String?;

          if (field != null && description != null) {
            if (errors[field] == null) {
              errors[field] = [];
            }
            errors[field]!.add(description);
          }
        }
      }
    }

    return ApiError(
      code: (json['code'] ?? 'N/A').toString(),
      title: json['message'] ?? 'Error desconocido',
      validationErrors: errors,
    );
  }

  String get message {
    if (validationErrors.isEmpty) {
      return title;
    }

    List<String> allErrorMessages = [];
    validationErrors.values.forEach((errorList) {
      allErrorMessages.addAll(errorList);
    });

    return allErrorMessages.join('\n');
  }
}

class ApiService {
  // Obtener la URL base desde las variables de entorno
  static String get baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000/api';
  static const int timeoutSeconds = 20;

  static Map<String, String> getHeaders(String? token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ✅ Request principal
  static Future<ApiResponse<T>> request<T>({
    required String endpoint,
    required String method,
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? extraHeaders,
    T Function(dynamic)? fromJson,
    Map<String, String>? queryParameters,
  }) async {
    try {
      var uri = Uri.parse('$baseUrl/$endpoint');
      if (queryParameters != null && queryParameters.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParameters);
      }

      final headers = {...getHeaders(token), ...?extraHeaders};

      debugPrint('📡 ${method.toUpperCase()} $uri');
      if (body != null) debugPrint('📦 Body: ${json.encode(body)}');

      http.Response response;

      switch (method.toUpperCase()) {
        case 'GET':
          response = await http
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: timeoutSeconds));
          break;
        case 'POST':
          response = await http
              .post(
                uri,
                headers: headers,
                body: body != null ? json.encode(body) : null,
              )
              .timeout(const Duration(seconds: timeoutSeconds));
          break;
        case 'PUT':
          response = await http
              .put(
                uri,
                headers: headers,
                body: body != null ? json.encode(body) : null,
              )
              .timeout(const Duration(seconds: timeoutSeconds));
          break;
        case 'PATCH':
          response = await http
              .patch(
                uri,
                headers: headers,
                body: body != null ? json.encode(body) : null,
              )
              .timeout(const Duration(seconds: timeoutSeconds));
          break;
        case 'DELETE':
          response = await http
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: timeoutSeconds));
          break;
        default:
          final errorTitle = 'Método HTTP no soportado: $method';
          return ApiResponse.error(
            description: 'Método HTTP no soportado',
            error: ApiError(
              code: 'INVALID_METHOD',
              title: errorTitle,
              validationErrors: {},
            ),
            statusCode: 405,
          );
      }

      debugPrint('✅ Status: ${response.statusCode}');
      debugPrint('✅ data: ${response.body}');
      debugPrint('Status: ${response.statusCode}');
      debugPrint('Headers de respuesta: ${response.headers}');
      debugPrint('Body: ${response.body}');
      if (response.isRedirect) {
        debugPrint('🔄 Redirect a: ${response.headers['location']}');
      }
      // Manejar respuestas vacías
      if (response.body.isEmpty) {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          return ApiResponse.success(
            description: 'Operación exitosa',
            data: null,
            statusCode: response.statusCode,
          );
        } else {
          final errorTitle = 'El servidor devolvió una respuesta vacía';
          return ApiResponse.error(
            description: 'Error desconocido',
            error: ApiError(
              code: 'EMPTY_RESPONSE',
              title: errorTitle,
              validationErrors: {},
            ),
            statusCode: response.statusCode,
          );
        }
      }

      // Decodificar respuesta
      final responseBody = json.decode(response.body) as Map<String, dynamic>;

      // Parsear con el nuevo formato
      return ApiResponse<T>.fromJson(
        responseBody,
        fromJson,
        response.statusCode,
      );
    } on TimeoutException {
      debugPrint('⏱️ Timeout');
      final errorTitle = 'Tiempo de espera agotado. Verifica tu conexión.';
      return ApiResponse.error(
        description: errorTitle,
        error: ApiError(
          code: 'TIMEOUT',
          title: errorTitle,
          validationErrors: {},
        ),
        statusCode: 408,
      );
    } on http.ClientException catch (e) {
      debugPrint('🔌 Client error: ${e.message}');
      final errorTitle = 'Error de conexión. Revisa tu conexión a internet.';
      return ApiResponse.error(
        description: errorTitle,
        error: ApiError(
          code: 'CONNECTION_ERROR',
          title: errorTitle,
          validationErrors: {},
        ),
        statusCode: 503,
      );
    } on FormatException catch (e) {
      debugPrint('📄 Format error: ${e.message}');
      final errorTitle = 'Error en el formato de la respuesta del servidor.';
      return ApiResponse.error(
        description: errorTitle,
        error: ApiError(
          code: 'FORMAT_ERROR',
          title: errorTitle,
          validationErrors: {},
        ),
        statusCode: 400,
      );
    } catch (e, stacktrace) {
      debugPrint('❌ Unexpected error: $e\n$stacktrace');
      final errorTitle = 'Error inesperado: ${e.toString()}';
      return ApiResponse.error(
        description: errorTitle,
        error: ApiError(
          code: 'UNEXPECTED_ERROR',
          title: errorTitle,
          validationErrors: {},
        ),
        statusCode: 500,
      );
    }
  }

  // ✅ Request autenticado con AuthProvider
  static Future<ApiResponse<T>> authenticatedRequest<T>({
    required AuthProvider authProvider,
    required String endpoint,
    required String method,
    Map<String, dynamic>? body,
    T Function(dynamic)? fromJson,
    Map<String, String>? queryParameters,
  }) async {
    String? token = authProvider.accessToken;

    if (token == null) {
      final errorTitle = 'No hay un token de acceso disponible.';
      return ApiResponse.error(
        description: 'No autorizado',
        error: ApiError(
          code: 'NO_TOKEN',
          title: errorTitle,
          validationErrors: {},
        ),
        statusCode: 401,
      );
    }

    var response = await request<T>(
      endpoint: endpoint,
      method: method,
      body: body,
      token: token,
      fromJson: fromJson,
      queryParameters: queryParameters,
    );

    // Si el token expiró (401), limpiar autenticación
    if (response.statusCode == 401) {
      debugPrint('🔄 Token expirado. Cerrando sesión...');
      await authProvider.clearAuth();
    }

    return response;
  }

  // ✅ Request multipart para subir archivos
  static Future<ApiResponse<T>> multipartRequest<T>({
    required String endpoint,
    required String method,
    Map<String, dynamic>? fields,
    Map<String, File>? files,
    String? token,
    Map<String, String>? extraHeaders,
    bool sendFieldsAsJson = false,
    String jsonFieldName = "metadata",
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/$endpoint');
      final request = http.MultipartRequest(method.toUpperCase(), url);

      debugPrint('📡 ${method.toUpperCase()} MULTIPART $url');

      // Headers
      final headers = getHeaders(token);
      if (extraHeaders != null) {
        headers.addAll(extraHeaders);
      }
      headers.remove('Content-Type');
      request.headers.addAll(headers);

      // Campos
      if (fields != null) {
        if (sendFieldsAsJson) {
          request.fields[jsonFieldName] = json.encode(fields);
          debugPrint('📦 JSON Field "$jsonFieldName": ${json.encode(fields)}');
        } else {
          fields.forEach((key, value) {
            if (value is Map || value is List) {
              request.fields[key] = json.encode(value);
              debugPrint('  ✅ $key (JSON): ${json.encode(value)}');
            } else if (value is num) {
              // Enviar números como JSON (sin comillas) para que el backend los reconozca como números
              request.fields[key] = value.toString();
              debugPrint(
                  '  ✅ $key (num→string): $value → "${value.toString()}"');
            } else if (value != null) {
              request.fields[key] = value.toString();
              debugPrint('  ✅ $key (string): "${value.toString()}"');
            }
          });
          debugPrint('📦 Fields enviados: ${request.fields}');
        }
      }

      // Archivos
      if (files != null && files.isNotEmpty) {
        for (final entry in files.entries) {
          final file = entry.value;
          final fieldName = entry.key;

          if (!await file.exists()) {
            throw Exception('El archivo ${file.path} no existe');
          }

          final stream = http.ByteStream(file.openRead());
          final length = await file.length();
          final filename = p.basename(file.path);

          final mimeType =
              lookupMimeType(file.path) ?? 'application/octet-stream';
          final contentType = MediaType.parse(mimeType);

          final multipartFile = http.MultipartFile(
            fieldName,
            stream,
            length,
            filename: filename,
            contentType:
                contentType, // El servidor ahora sabe QUÉ está recibiendo
          );
          request.files.add(multipartFile);

          debugPrint(
              '📎 Archivo agregado: $fieldName = $filename (${length} bytes)');
        }
      }

      // Enviar request
      final streamedResponse =
          await request.send().timeout(const Duration(seconds: timeoutSeconds));

      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('✅ Status: ${response.statusCode}');

      if (response.body.isEmpty) {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          return ApiResponse.success(
              description: 'Operación exitosa',
              data: null,
              statusCode: response.statusCode);
        } else {
          return ApiResponse.error(
            description: 'El servidor devolvió una respuesta vacía',
            error: ApiError(
              code: 'EMPTY_RESPONSE',
              title: 'Error del servidor',
              validationErrors: {
                'raw_body': [response.body]
              },
            ),
            statusCode: response.statusCode,
          );
        }
      }

// 2. Intentar decodificar el JSON de forma segura (NUEVO)
      dynamic responseBody;
      try {
        responseBody = json.decode(response.body);
      } catch (e) {
        debugPrint('❌ Error: La respuesta no es un JSON válido.');

        return ApiResponse.error(
          description: 'Respuesta del servidor no válida',
          error: ApiError(
            code: 'INVALID_FORMAT',
            title: 'El servidor no respondió en formato JSON',
            // ✅ CORRECCIÓN: Envolvemos response.body en una lista []
            validationErrors: {
              'raw_body': [response.body]
            },
          ),
          statusCode: response.statusCode,
        );
      }

      debugPrint('📥 Response: $responseBody');

// 3. Diferenciar Éxito de Error de API
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse<T>.fromJson(
            responseBody, fromJson, response.statusCode);
      } else {
        // Aquí manejas los errores que TU API sí manda en JSON (ej: campos obligatorios)

        // Crear un Map para pasar a ApiError.fromJson con el array de errores
        final errorMap = {
          'message': responseBody['message'] ?? 'Error en la petición',
          'error': responseBody['error'], // Pasa el array directamente
        };

        return ApiResponse.error(
          description: responseBody['message'] ?? 'Error en la petición',
          error: ApiError.fromJson(errorMap),
          statusCode: response.statusCode,
        );
      }
    } on TimeoutException {
      debugPrint('⏱️ Timeout');
      final errorTitle = 'Tiempo de espera agotado. Verifica tu conexión.';
      return ApiResponse.error(
        description: errorTitle,
        error: ApiError(
          code: 'TIMEOUT',
          title: errorTitle,
          validationErrors: {},
        ),
        statusCode: 408,
      );
    } on http.ClientException catch (e) {
      debugPrint('🔌 Client error: ${e.message}');
      final errorTitle = 'Error de conexión. Revisa tu conexión a internet.';
      return ApiResponse.error(
        description: errorTitle,
        error: ApiError(
          code: 'CONNECTION_ERROR',
          title: errorTitle,
          validationErrors: {},
        ),
        statusCode: 503,
      );
    } on FormatException catch (e) {
      debugPrint('📄 Format error: ${e.message}');
      final errorTitle = 'Error en el formato de la respuesta del servidor.';
      return ApiResponse.error(
        description: errorTitle,
        error: ApiError(
          code: 'FORMAT_ERROR',
          title: errorTitle,
          validationErrors: {},
        ),
        statusCode: 400,
      );
    } catch (e, stacktrace) {
      debugPrint('❌ Unexpected error: $e\n$stacktrace');
      final errorTitle = 'Error inesperado: ${e.toString()}';
      return ApiResponse.error(
        description: errorTitle,
        error: ApiError(
          code: 'UNEXPECTED_ERROR',
          title: errorTitle,
          validationErrors: {},
        ),
        statusCode: 500,
      );
    }
  }

  // ✅ Request multipart con JSON en body + archivo
  // El JSON va en el content-type application/json, la imagen como multipart
  static Future<ApiResponse<T>> multipartJsonBody<T>({
    required String endpoint,
    required String method,
    required Map<String, dynamic> jsonBody,
    required File imageFile,
    required String imageFieldName,
    String? token,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/$endpoint');
      final request = http.MultipartRequest(method.toUpperCase(), url);

      debugPrint('📡 ${method.toUpperCase()} MULTIPART $url');

      // Headers
      final headers = getHeaders(token);
      headers.remove('Content-Type'); // MultipartRequest lo gestiona
      request.headers.addAll(headers);

      // Convertir jsonBody a query parameters para preservar tipos
      // Esto permite que el backend reciba edad como número
      final bodyJson = json.encode(jsonBody);
      debugPrint('📦 JSON Body: $bodyJson');

      // Agregar como campo especial
      request.fields['metadata'] = bodyJson;

      // Imagen
      if (await imageFile.exists()) {
        final stream = http.ByteStream(imageFile.openRead());
        final length = await imageFile.length();
        final filename = p.basename(imageFile.path);
        final mimeType =
            lookupMimeType(imageFile.path) ?? 'application/octet-stream';
        final contentType = MediaType.parse(mimeType);

        final multipartFile = http.MultipartFile(
          imageFieldName,
          stream,
          length,
          filename: filename,
          contentType: contentType,
        );
        request.files.add(multipartFile);

        debugPrint('📎 Imagen: $imageFieldName = $filename ($length bytes)');
      }

      // Enviar
      final streamedResponse =
          await request.send().timeout(const Duration(seconds: timeoutSeconds));
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('✅ Status: ${response.statusCode}');

      if (response.body.isEmpty) {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          return ApiResponse.success(
              description: 'Operación exitosa',
              data: null,
              statusCode: response.statusCode);
        } else {
          return ApiResponse.error(
            description: 'Respuesta vacía del servidor',
            error: ApiError(
              code: 'EMPTY_RESPONSE',
              title: 'Error',
              validationErrors: {},
            ),
            statusCode: response.statusCode,
          );
        }
      }

      // Decodificar respuesta
      dynamic responseBody;
      try {
        responseBody = json.decode(response.body);
      } catch (e) {
        return ApiResponse.error(
          description: 'Respuesta inválida',
          error: ApiError(
            code: 'INVALID_FORMAT',
            title: 'El servidor no respondió con JSON válido',
            validationErrors: {},
          ),
          statusCode: response.statusCode,
        );
      }

      debugPrint('📥 Response: $responseBody');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse<T>.fromJson(
            responseBody, fromJson, response.statusCode);
      } else {
        final errorMap = {
          'message': responseBody['message'] ?? 'Error',
          'error': responseBody['error'],
        };

        return ApiResponse.error(
          description: responseBody['message'] ?? 'Error en la petición',
          error: ApiError.fromJson(errorMap),
          statusCode: response.statusCode,
        );
      }
    } catch (e, st) {
      debugPrint('❌ Error: $e\n$st');
      return ApiResponse.error(
        description: 'Error inesperado',
        error: ApiError(
          code: 'UNEXPECTED_ERROR',
          title: e.toString(),
          validationErrors: {},
        ),
        statusCode: 500,
      );
    }
  }

  // ✅ Request multipart con JSON en body + archivo
  // El JSON va en el content-type application/json, la imagen como multipart
  static Future<ApiResponse<T>> multipartWithJsonBody<T>({
    required String endpoint,
    required String method,
    required Map<String, dynamic> jsonBody,
    Map<String, File>? files,
    String? token,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/$endpoint');
      final request = http.MultipartRequest(method.toUpperCase(), url);

      debugPrint('📡 ${method.toUpperCase()} MULTIPART (JSON+FILE) $url');

      // Headers - importante NO poner Content-Type, MultipartRequest lo gestiona
      final headers = getHeaders(token);
      headers.remove('Content-Type');
      request.headers.addAll(headers);

      // Agregar el JSON body como campo
      request.fields['data'] = json.encode(jsonBody);
      debugPrint('📦 JSON Body: ${json.encode(jsonBody)}');

      // Archivos
      if (files != null && files.isNotEmpty) {
        for (final entry in files.entries) {
          final file = entry.value;
          final fieldName = entry.key;

          if (!await file.exists()) {
            throw Exception('El archivo ${file.path} no existe');
          }

          final stream = http.ByteStream(file.openRead());
          final length = await file.length();
          final filename = p.basename(file.path);
          final mimeType =
              lookupMimeType(file.path) ?? 'application/octet-stream';
          final contentType = MediaType.parse(mimeType);

          final multipartFile = http.MultipartFile(
            fieldName,
            stream,
            length,
            filename: filename,
            contentType: contentType,
          );
          request.files.add(multipartFile);

          debugPrint(
              '📎 Archivo: $fieldName = $filename (${length} bytes, $mimeType)');
        }
      }

      // Enviar
      final streamedResponse =
          await request.send().timeout(const Duration(seconds: timeoutSeconds));
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('✅ Status: ${response.statusCode}');

      if (response.body.isEmpty) {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          return ApiResponse.success(
              description: 'Operación exitosa',
              data: null,
              statusCode: response.statusCode);
        } else {
          return ApiResponse.error(
            description: 'El servidor devolvió una respuesta vacía',
            error: ApiError(
              code: 'EMPTY_RESPONSE',
              title: 'Error del servidor',
              validationErrors: {
                'raw_body': [response.body]
              },
            ),
            statusCode: response.statusCode,
          );
        }
      }

      // Decodificar respuesta
      dynamic responseBody;
      try {
        responseBody = json.decode(response.body);
      } catch (e) {
        debugPrint('❌ Respuesta no es JSON válido');
        return ApiResponse.error(
          description: 'Respuesta del servidor no válida',
          error: ApiError(
            code: 'INVALID_FORMAT',
            title: 'El servidor no respondió en formato JSON',
            validationErrors: {
              'raw_body': [response.body]
            },
          ),
          statusCode: response.statusCode,
        );
      }

      debugPrint('📥 Response: $responseBody');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse<T>.fromJson(
            responseBody, fromJson, response.statusCode);
      } else {
        final errorMap = {
          'message': responseBody['message'] ?? 'Error en la petición',
          'error': responseBody['error'],
        };

        return ApiResponse.error(
          description: responseBody['message'] ?? 'Error en la petición',
          error: ApiError.fromJson(errorMap),
          statusCode: response.statusCode,
        );
      }
    } on TimeoutException {
      debugPrint('⏱️ Timeout');
      final errorTitle = 'Tiempo de espera agotado. Verifica tu conexión.';
      return ApiResponse.error(
        description: errorTitle,
        error: ApiError(
          code: 'TIMEOUT',
          title: errorTitle,
          validationErrors: {},
        ),
        statusCode: 408,
      );
    } on http.ClientException catch (e) {
      debugPrint('🔌 Client error: ${e.message}');
      final errorTitle = 'Error de conexión. Revisa tu conexión a internet.';
      return ApiResponse.error(
        description: errorTitle,
        error: ApiError(
          code: 'CONNECTION_ERROR',
          title: errorTitle,
          validationErrors: {},
        ),
        statusCode: 503,
      );
    } catch (e, stacktrace) {
      debugPrint('❌ Error: $e\n$stacktrace');
      final errorTitle = 'Error inesperado: ${e.toString()}';
      return ApiResponse.error(
        description: errorTitle,
        error: ApiError(
          code: 'UNEXPECTED_ERROR',
          title: errorTitle,
          validationErrors: {},
        ),
        statusCode: 500,
      );
    }
  }
}
