import 'package:flutter/foundation.dart';

import '../../domain/entities/project_entity.dart';
import '../../domain/repositories/project_repository.dart';

class ProjectProvider extends ChangeNotifier {
  ProjectProvider(this.repository);

  final ProjectRepository repository;

  List<ProjectEntity> projects = const [];
  bool isLoading = false;
  String? error;

  Future<void> loadProjects() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      projects = await repository.getProjects();
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
