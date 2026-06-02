import 'package:bloc/bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:prolab/features/legal/data/repositories/legal_repository.dart';
import 'package:prolab/features/legal/presentation/bloc/legal_document_state.dart';

class LegalDocumentCubit extends Cubit<LegalDocumentState> {
  final LegalRepository _legalRepository;
  final LegalDocumentType _documentType;

  LegalDocumentCubit({
    required LegalRepository legalRepository,
    required LegalDocumentType documentType,
  })  : _legalRepository = legalRepository,
        _documentType = documentType,
        super(const LegalDocumentState()) {
    // DIQQAT: Bu yerda loadDocument() chaqirilmaydi,
    // chunki til kodini UI dan olishimiz kerak.
  }

  Future<void> loadDocument(String languageCode) async {
    emit(state.copyWith(status: LegalStatus.loading));

    try {
      // Repositoryga til kodini (uz, ru, en, kaa) berib yuboramiz
      final content = await _legalRepository.getDocumentContent(_documentType, languageCode);

      // Sarlavhani ham tarjima qilamiz
      final title = _documentType == LegalDocumentType.termsOfService
          ? 'terms_of_use'.tr()
          : 'privacy_policy'.tr();

      emit(state.copyWith(
        status: LegalStatus.success,
        title: title,
        content: content,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: LegalStatus.failure,
        errorMessage: 'Hujjatni yuklashda xatolik yuz berdi.',
      ));
    }
  }
}