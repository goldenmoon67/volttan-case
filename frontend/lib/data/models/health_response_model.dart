import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'health_response_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class HealthResponseModel extends Equatable {
  const HealthResponseModel({
    required this.status,
    this.service,
    this.version,
    this.database,
    this.error,
  });

  final String status;
  final String? service;
  final String? version;
  final String? database;
  final String? error;

  factory HealthResponseModel.fromJson(Map<String, dynamic> json) =>
      _$HealthResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$HealthResponseModelToJson(this);

  HealthResponseModel copyWith({
    String? status,
    String? service,
    String? version,
    String? database,
    String? error,
  }) {
    return HealthResponseModel(
      status: status ?? this.status,
      service: service ?? this.service,
      version: version ?? this.version,
      database: database ?? this.database,
      error: error ?? this.error,
    );
  }

  bool get isHealthy => status == 'healthy';

  @override
  List<Object?> get props => [status, service, version, database, error];
}
