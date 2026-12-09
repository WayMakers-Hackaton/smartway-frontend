import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('pt')
  ];

  /// No description provided for @appTitulo.
  ///
  /// In pt, this message translates to:
  /// **'SmartWay'**
  String get appTitulo;

  /// No description provided for @tentarDeNovo.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get tentarDeNovo;

  /// No description provided for @atualizar.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar'**
  String get atualizar;

  /// No description provided for @sim.
  ///
  /// In pt, this message translates to:
  /// **'Sim'**
  String get sim;

  /// No description provided for @nao.
  ///
  /// In pt, this message translates to:
  /// **'Não'**
  String get nao;

  /// No description provided for @erroTimeout.
  ///
  /// In pt, this message translates to:
  /// **'A API demorou para responder. Tente de novo.'**
  String get erroTimeout;

  /// No description provided for @erroSemConexao.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão com a API. Confira o Wi-Fi e o endereço do servidor.'**
  String get erroSemConexao;

  /// No description provided for @erroHttp.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível concluir (erro {codigo}). Tente de novo.'**
  String erroHttp(int codigo);

  /// No description provided for @erroInesperado.
  ///
  /// In pt, this message translates to:
  /// **'Algo deu errado. Tente de novo.'**
  String get erroInesperado;

  /// No description provided for @inicioIntro.
  ///
  /// In pt, this message translates to:
  /// **'Veja se o caminho serve para você antes de sair de casa.'**
  String get inicioIntro;

  /// No description provided for @inicioCarregando.
  ///
  /// In pt, this message translates to:
  /// **'Carregando destinos'**
  String get inicioCarregando;

  /// No description provided for @inicioParaOnde.
  ///
  /// In pt, this message translates to:
  /// **'Para onde você vai?'**
  String get inicioParaOnde;

  /// No description provided for @inicioNenhumCaminho.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum caminho cadastrado ainda.'**
  String get inicioNenhumCaminho;

  /// No description provided for @inicioSaindoDe.
  ///
  /// In pt, this message translates to:
  /// **'Saindo de {origem}'**
  String inicioSaindoDe(String origem);

  /// No description provided for @inicioOQueEvitar.
  ///
  /// In pt, this message translates to:
  /// **'O que você precisa evitar?'**
  String get inicioOQueEvitar;

  /// No description provided for @inicioSalvoNoCelular.
  ///
  /// In pt, this message translates to:
  /// **'Fica salvo só neste celular.'**
  String get inicioSalvoNoCelular;

  /// No description provided for @inicioVerCaminhos.
  ///
  /// In pt, this message translates to:
  /// **'Ver caminhos'**
  String get inicioVerCaminhos;

  /// No description provided for @obstaculoDegrau.
  ///
  /// In pt, this message translates to:
  /// **'Degrau'**
  String get obstaculoDegrau;

  /// No description provided for @obstaculoBloqueio.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueio'**
  String get obstaculoBloqueio;

  /// No description provided for @obstaculoSemRampa.
  ///
  /// In pt, this message translates to:
  /// **'Sem rampa'**
  String get obstaculoSemRampa;

  /// No description provided for @obstaculoPisoIrregular.
  ///
  /// In pt, this message translates to:
  /// **'Piso irregular'**
  String get obstaculoPisoIrregular;

  /// No description provided for @obstaculoDegrauDescricao.
  ///
  /// In pt, this message translates to:
  /// **'Escada ou degrau no caminho'**
  String get obstaculoDegrauDescricao;

  /// No description provided for @obstaculoBloqueioDescricao.
  ///
  /// In pt, this message translates to:
  /// **'Obra, carro ou objeto bloqueando'**
  String get obstaculoBloqueioDescricao;

  /// No description provided for @obstaculoSemRampaDescricao.
  ///
  /// In pt, this message translates to:
  /// **'Falta rampa de acesso'**
  String get obstaculoSemRampaDescricao;

  /// No description provided for @obstaculoPisoIrregularDescricao.
  ///
  /// In pt, this message translates to:
  /// **'Piso irregular ou sem calçada'**
  String get obstaculoPisoIrregularDescricao;

  /// No description provided for @pisoRegular.
  ///
  /// In pt, this message translates to:
  /// **'Regular'**
  String get pisoRegular;

  /// No description provided for @pisoIrregular.
  ///
  /// In pt, this message translates to:
  /// **'Irregular'**
  String get pisoIrregular;

  /// No description provided for @pisoSemCalcada.
  ///
  /// In pt, this message translates to:
  /// **'Sem calçada'**
  String get pisoSemCalcada;

  /// No description provided for @statusAcessivel.
  ///
  /// In pt, this message translates to:
  /// **'Acessível'**
  String get statusAcessivel;

  /// No description provided for @statusBarreira.
  ///
  /// In pt, this message translates to:
  /// **'Barreira'**
  String get statusBarreira;

  /// No description provided for @statusDesatualizado.
  ///
  /// In pt, this message translates to:
  /// **'Desatualizado'**
  String get statusDesatualizado;

  /// No description provided for @statusSemInformacao.
  ///
  /// In pt, this message translates to:
  /// **'Sem informação'**
  String get statusSemInformacao;

  /// No description provided for @statusSemantico.
  ///
  /// In pt, this message translates to:
  /// **'Status: {status}'**
  String statusSemantico(String status);

  /// No description provided for @percursoTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Até {destino}'**
  String percursoTitulo(String destino);

  /// No description provided for @percursoCarregando.
  ///
  /// In pt, this message translates to:
  /// **'Carregando caminhos'**
  String get percursoCarregando;

  /// No description provided for @percursoNenhumCaminho.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum caminho cadastrado para este destino.'**
  String get percursoNenhumCaminho;

  /// No description provided for @percursoMapaSemantica.
  ///
  /// In pt, this message translates to:
  /// **'Mapa do caminho {nome}. Os mesmos trechos estão na lista abaixo.'**
  String percursoMapaSemantica(String nome);

  /// No description provided for @percursoResumo.
  ///
  /// In pt, this message translates to:
  /// **'{nome}: {distancia}, {quantidade, plural, =1{1 trecho} other{{quantidade} trechos}}'**
  String percursoResumo(String nome, String distancia, int quantidade);

  /// No description provided for @percursoVereditoBarreira.
  ///
  /// In pt, this message translates to:
  /// **'Tem barreira para você neste caminho.'**
  String get percursoVereditoBarreira;

  /// No description provided for @percursoVereditoIncerto.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma barreira conhecida, mas há trechos sem informação recente.'**
  String get percursoVereditoIncerto;

  /// No description provided for @percursoVereditoAcessivel.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma barreira conhecida para você.'**
  String get percursoVereditoAcessivel;

  /// No description provided for @percursoContagem.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade} {status}'**
  String percursoContagem(int quantidade, String status);

  /// No description provided for @percursoContagemSemantica.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{1 trecho} other{{quantidade} trechos}} {status}'**
  String percursoContagemSemantica(int quantidade, String status);

  /// No description provided for @percursoPerfilVazio.
  ///
  /// In pt, this message translates to:
  /// **'Você não marcou nada para evitar, então nenhum trecho aparece como barreira.'**
  String get percursoPerfilVazio;

  /// No description provided for @percursoMotivo.
  ///
  /// In pt, this message translates to:
  /// **'Motivo: {motivos}'**
  String percursoMotivo(String motivos);

  /// No description provided for @percursoTrechoNumero.
  ///
  /// In pt, this message translates to:
  /// **'Trecho {numero}'**
  String percursoTrechoNumero(int numero);

  /// No description provided for @trechoSemRegistro.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém registrou este trecho ainda.'**
  String get trechoSemRegistro;

  /// No description provided for @trechoVisto.
  ///
  /// In pt, this message translates to:
  /// **'Visto em {quando}.'**
  String trechoVisto(String quando);

  /// No description provided for @trechoUltimaInformacao.
  ///
  /// In pt, this message translates to:
  /// **'Última informação em {quando}: {condicao}.'**
  String trechoUltimaInformacao(String quando, String condicao);

  /// No description provided for @registrarObservacao.
  ///
  /// In pt, this message translates to:
  /// **'Registrar observação'**
  String get registrarObservacao;

  /// No description provided for @observacaoRegistrada.
  ///
  /// In pt, this message translates to:
  /// **'Observação registrada. Status atualizado.'**
  String get observacaoRegistrada;

  /// No description provided for @registrarInstrucao.
  ///
  /// In pt, this message translates to:
  /// **'Conte como o trecho está agora. A data é a de hoje e seu nome não é guardado.'**
  String get registrarInstrucao;

  /// No description provided for @perguntaPiso.
  ///
  /// In pt, this message translates to:
  /// **'Como está o piso?'**
  String get perguntaPiso;

  /// No description provided for @perguntaDegrau.
  ///
  /// In pt, this message translates to:
  /// **'Tem degrau ou escada?'**
  String get perguntaDegrau;

  /// No description provided for @perguntaRampa.
  ///
  /// In pt, this message translates to:
  /// **'Tem rampa de acesso?'**
  String get perguntaRampa;

  /// No description provided for @perguntaBloqueio.
  ///
  /// In pt, this message translates to:
  /// **'Está bloqueado (obra, carro, objeto)?'**
  String get perguntaBloqueio;

  /// No description provided for @escolhaUmaOpcao.
  ///
  /// In pt, this message translates to:
  /// **'Escolha uma opção.'**
  String get escolhaUmaOpcao;

  /// No description provided for @respondaTodas.
  ///
  /// In pt, this message translates to:
  /// **'Responda as quatro perguntas antes de enviar.'**
  String get respondaTodas;

  /// No description provided for @detalhesRotulo.
  ///
  /// In pt, this message translates to:
  /// **'Detalhes (opcional)'**
  String get detalhesRotulo;

  /// No description provided for @detalhesDica.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: rampa com buraco no meio'**
  String get detalhesDica;

  /// No description provided for @enviando.
  ///
  /// In pt, this message translates to:
  /// **'Enviando...'**
  String get enviando;

  /// No description provided for @enviarObservacao.
  ///
  /// In pt, this message translates to:
  /// **'Enviar observação'**
  String get enviarObservacao;

  /// No description provided for @historicoTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Histórico deste trecho'**
  String get historicoTitulo;

  /// No description provided for @historicoCarregando.
  ///
  /// In pt, this message translates to:
  /// **'Carregando histórico'**
  String get historicoCarregando;

  /// No description provided for @dataHora.
  ///
  /// In pt, this message translates to:
  /// **'{data} às {hora}'**
  String dataHora(String data, String hora);

  /// No description provided for @quandoComTempo.
  ///
  /// In pt, this message translates to:
  /// **'{dataHora} ({tempo})'**
  String quandoComTempo(String dataHora, String tempo);

  /// No description provided for @tempoHoje.
  ///
  /// In pt, this message translates to:
  /// **'hoje'**
  String get tempoHoje;

  /// No description provided for @tempoOntem.
  ///
  /// In pt, this message translates to:
  /// **'ontem'**
  String get tempoOntem;

  /// No description provided for @tempoDias.
  ///
  /// In pt, this message translates to:
  /// **'há {dias} dias'**
  String tempoDias(int dias);

  /// No description provided for @condicaoPiso.
  ///
  /// In pt, this message translates to:
  /// **'piso {piso}'**
  String condicaoPiso(String piso);

  /// No description provided for @condicaoComDegrau.
  ///
  /// In pt, this message translates to:
  /// **'tem degrau'**
  String get condicaoComDegrau;

  /// No description provided for @condicaoSemDegrau.
  ///
  /// In pt, this message translates to:
  /// **'sem degrau'**
  String get condicaoSemDegrau;

  /// No description provided for @condicaoComRampa.
  ///
  /// In pt, this message translates to:
  /// **'tem rampa'**
  String get condicaoComRampa;

  /// No description provided for @condicaoSemRampa.
  ///
  /// In pt, this message translates to:
  /// **'sem rampa'**
  String get condicaoSemRampa;

  /// No description provided for @condicaoBloqueado.
  ///
  /// In pt, this message translates to:
  /// **'bloqueado'**
  String get condicaoBloqueado;

  /// No description provided for @condicaoLivre.
  ///
  /// In pt, this message translates to:
  /// **'livre'**
  String get condicaoLivre;

  /// No description provided for @metros.
  ///
  /// In pt, this message translates to:
  /// **'{valor} m'**
  String metros(int valor);

  /// No description provided for @quilometros.
  ///
  /// In pt, this message translates to:
  /// **'{valor} km'**
  String quilometros(String valor);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'pt': return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
