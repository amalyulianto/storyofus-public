import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pointofu_flutter/core/data/report_repository.dart';

class ReportState {
  final bool isSubmitting;
  final bool isSuccess;
  final String? errorMessage;

  ReportState({
    this.isSubmitting = false,
    this.isSuccess = false,
    this.errorMessage,
  });

  ReportState copyWith({
    bool? isSubmitting,
    bool? isSuccess,
    String? errorMessage,
  }) {
    return ReportState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage,
    );
  }
}

class ReportNotifier extends Notifier<ReportState> {
  late final ReportRepository _reportRepository;

  @override
  ReportState build() {
    _reportRepository = ReportRepository();
    return ReportState();
  }

  void reset() {
    state = ReportState();
  }

  String _sanitizeInput(String input) {
    // 1. Strip null bytes to prevent injection/truncation exploits
    String clean = input.replaceAll('\x00', '').trim();
    // 2. Strip HTML/Script tags to prevent stored XSS (Cross-Site Scripting)
    clean = clean.replaceAll(RegExp(r'<[^>]*>'), '');
    return clean;
  }

  Future<bool> submitReport({
    required String type,
    required String message,
    required String email,
  }) async {
    state = state.copyWith(isSubmitting: true);

    final rawEmail = email.trim();
    String? sanitizedEmail;
    if (rawEmail.isNotEmpty) {
      if (rawEmail.length > 100) {
        state = state.copyWith(
          isSubmitting: false,
          errorMessage: "Email must not exceed 100 characters.",
        );
        return false;
      }
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(rawEmail)) {
        state = state.copyWith(
          isSubmitting: false,
          errorMessage: "Please enter a valid email address.",
        );
        return false;
      }
      sanitizedEmail = _sanitizeInput(rawEmail);
    }

    final rawMessage = message.trim();
    if (rawMessage.isEmpty) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: "Please describe the issue.",
      );
      return false;
    }
    if (rawMessage.length > 2000) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: "Description must not exceed 2000 characters.",
      );
      return false;
    }

    final sanitizedMessage = _sanitizeInput(rawMessage);

    try {
      await _reportRepository.submitReport(
        type: type,
        message: sanitizedMessage,
        email: sanitizedEmail,
      );
      state = state.copyWith(
        isSubmitting: false,
        isSuccess: true,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: "Could not submit report. Please try again.",
      );
      return false;
    }
  }
}

final reportProvider = NotifierProvider<ReportNotifier, ReportState>(() {
  return ReportNotifier();
});
