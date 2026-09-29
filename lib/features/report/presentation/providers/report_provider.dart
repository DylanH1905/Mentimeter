import 'package:flutter/foundation.dart';

import '../../domain/entities/report_entity.dart';
import '../../domain/repositories/report_repository.dart';

class ReportProvider extends ChangeNotifier {
  ReportProvider(this.repository);

  final ReportRepository repository;

  ReportEntity? report;
  bool isLoading = false;
  String? error;

  Future<void> loadReport(String projectId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      report = await repository.getReport(projectId);
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
