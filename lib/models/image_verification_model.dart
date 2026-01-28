// lib/models/image_verification_model.dart

class ImageVerificationResponse {
  final bool faceDetected;
  final int facesCount;
  final String status;

  ImageVerificationResponse({
    required this.faceDetected,
    required this.facesCount,
    required this.status,
  });

  factory ImageVerificationResponse.fromJson(Map<String, dynamic> json) {
    return ImageVerificationResponse(
      faceDetected: json['face_detected'] ?? false,
      facesCount: json['faces_count'] ?? 0,
      status: json['status'] ?? 'unknown',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'face_detected': faceDetected,
      'faces_count': facesCount,
      'status': status,
    };
  }

  @override
  String toString() =>
      'ImageVerificationResponse(faceDetected: $faceDetected, facesCount: $facesCount, status: $status)';
}
