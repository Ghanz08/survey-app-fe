import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SurveyModel {
  final int id;
  final int userId;
  final String longitudeX;
  final String latitudeY;
  final String alamatKeterangan;
  final String? alamatGoogle;
  final String? foto;
  final String? dokumen;
  final String? dokumenKeterangan;
  final String status; // TERSIMPAN, TERKIRIM, atau TERVERIFIKASI
  final DateTime tglSurvey;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Relasi user (optional)
  final String? surveyor;

  SurveyModel({
    required this.id,
    required this.userId,
    required this.longitudeX,
    required this.latitudeY,
    required this.alamatKeterangan,
    this.alamatGoogle,
    this.foto,
    this.dokumen,
    this.dokumenKeterangan,
    required this.status,
    required this.tglSurvey,
    required this.createdAt,
    this.updatedAt,
    this.surveyor,
  });

  // Getters
  bool get isDraft => status == 'TERSIMPAN';
  bool get isSubmitted => status == 'TERKIRIM';
  bool get isVerified => status == 'TERVERIFIKASI';

  String get statusText {
    switch (status) {
      case 'TERSIMPAN':
        return 'Draft';
      case 'TERKIRIM':
        return 'Terkirim';
      case 'TERVERIFIKASI':
        return 'Terverifikasi';
      default:
        return status;
    }
  }

  // Permission helpers
  bool canEdit({bool isAdmin = false}) {
    // Only TERSIMPAN can be edited
    return isDraft;
  }

  bool canDelete({bool isAdmin = false, bool isOwner = false}) {
    if (isVerified) return false; // TERVERIFIKASI: Nobody
    if (isDraft) return isOwner || isAdmin; // TERSIMPAN: Owner or Admin
    if (isSubmitted) return isAdmin; // TERKIRIM: Admin only
    return false;
  }

  bool canSubmit({bool isAdmin = false, bool isOwner = false}) {
    // Only TERSIMPAN can be submitted, and only by owner (not admin)
    return isDraft && isOwner;
  }

  bool canVerify({bool isAdmin = false}) {
    // Only TERKIRIM can be verified, and only by admin
    return isSubmitted && isAdmin;
  }

  // Get coordinates as double
  double get longitude => double.tryParse(longitudeX) ?? 0.0;
  double get latitude => double.tryParse(latitudeY) ?? 0.0;

  // UI Helpers
  Color get statusColor {
    switch (status) {
      case 'TERSIMPAN':
        return Colors.amber;
      case 'TERKIRIM':
        return Colors.blue;
      case 'TERVERIFIKASI':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData get statusIcon {
    switch (status) {
      case 'TERSIMPAN':
        return Icons.drafts;
      case 'TERKIRIM':
        return Icons.send;
      case 'TERVERIFIKASI':
        return Icons.verified;
      default:
        return Icons.assignment;
    }
  }

  String get formattedDate {
    return DateFormat('dd MMM yyyy, HH:mm').format(tglSurvey);
  }

  // From JSON
  factory SurveyModel.fromJson(Map<String, dynamic> json) {
    return SurveyModel(
      id: json['id_survey'] ?? json['id'] ?? 0,
      userId: json['id_user'] ?? json['user_id'] ?? 0,
      longitudeX: json['longitude_x']?.toString() ?? '0',
      latitudeY: json['latitude_y']?.toString() ?? '0',
      alamatKeterangan: json['alamat_keterangan'] ?? '',
      alamatGoogle: json['alamat_google'],
      foto: json['foto'],
      dokumen: json['dokumen'],
      dokumenKeterangan: json['dokumen_keterangan'],
      status: json['status'] ?? 'TERSIMPAN',
      tglSurvey: json['tgl_survey'] != null
          ? DateTime.parse(json['tgl_survey'])
          : DateTime.now(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      surveyor: json['surveyor'],
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'longitude_x': longitudeX,
      'latitude_y': latitudeY,
      'alamat_keterangan': alamatKeterangan,
      'alamat_google': alamatGoogle,
      'foto': foto,
      'dokumen': dokumen,
      'dokumen_keterangan': dokumenKeterangan,
      'status': status,
      'tgl_survey': tglSurvey.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'surveyor': surveyor,
    };
  }

  // Copy with
  SurveyModel copyWith({
    int? id,
    int? userId,
    String? longitudeX,
    String? latitudeY,
    String? alamatKeterangan,
    String? alamatGoogle,
    String? foto,
    String? dokumen,
    String? dokumenKeterangan,
    String? status,
    DateTime? tglSurvey,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? surveyor,
  }) {
    return SurveyModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      longitudeX: longitudeX ?? this.longitudeX,
      latitudeY: latitudeY ?? this.latitudeY,
      alamatKeterangan: alamatKeterangan ?? this.alamatKeterangan,
      alamatGoogle: alamatGoogle ?? this.alamatGoogle,
      foto: foto ?? this.foto,
      dokumen: dokumen ?? this.dokumen,
      dokumenKeterangan: dokumenKeterangan ?? this.dokumenKeterangan,
      status: status ?? this.status,
      tglSurvey: tglSurvey ?? this.tglSurvey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      surveyor: surveyor ?? this.surveyor,
    );
  }
}
