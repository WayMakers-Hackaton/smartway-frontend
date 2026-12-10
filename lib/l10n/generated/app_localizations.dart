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
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('pt')];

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
  /// **'O servidor demorou para responder. Tente de novo.'**
  String get erroTimeout;

  /// No description provided for @erroSemConexao.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão com o servidor. Confira a internet e tente de novo.'**
  String get erroSemConexao;

  /// No description provided for @erroHttp.
  ///
  /// In pt, this message translates to:
  /// **'Serviço indisponível no momento (erro {codigo}). Tente de novo.'**
  String erroHttp(int codigo);

  /// No description provided for @erroInesperado.
  ///
  /// In pt, this message translates to:
  /// **'Algo deu errado. Tente de novo.'**
  String get erroInesperado;

  /// No description provided for @inicioTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Para onde você vai?'**
  String get inicioTitulo;

  /// No description provided for @inicioCarregando.
  ///
  /// In pt, this message translates to:
  /// **'Carregando destinos'**
  String get inicioCarregando;

  /// No description provided for @inicioEscolhaDestino.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o destino'**
  String get inicioEscolhaDestino;

  /// No description provided for @inicioDestinoSemantica.
  ///
  /// In pt, this message translates to:
  /// **'Destino: {destino}. Toque para trocar.'**
  String inicioDestinoSemantica(String destino);

  /// No description provided for @inicioNenhumCaminho.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum caminho cadastrado ainda.'**
  String get inicioNenhumCaminho;

  /// No description provided for @inicioSaindoDe.
  ///
  /// In pt, this message translates to:
  /// **'Saindo de: {origem}'**
  String inicioSaindoDe(String origem);

  /// No description provided for @inicioMeDesloco.
  ///
  /// In pt, this message translates to:
  /// **'Eu me desloco de'**
  String get inicioMeDesloco;

  /// No description provided for @inicioQueroEvitar.
  ///
  /// In pt, this message translates to:
  /// **'Quero evitar'**
  String get inicioQueroEvitar;

  /// No description provided for @inicioSalvo.
  ///
  /// In pt, this message translates to:
  /// **'Fica salvo para a próxima vez.'**
  String get inicioSalvo;

  /// No description provided for @inicioVerCondicoes.
  ///
  /// In pt, this message translates to:
  /// **'Ver condições do caminho'**
  String get inicioVerCondicoes;

  /// No description provided for @deslocamentoCadeiraDeRodas.
  ///
  /// In pt, this message translates to:
  /// **'Cadeira de rodas'**
  String get deslocamentoCadeiraDeRodas;

  /// No description provided for @deslocamentoAndadorOuMuletas.
  ///
  /// In pt, this message translates to:
  /// **'Andador ou muletas'**
  String get deslocamentoAndadorOuMuletas;

  /// No description provided for @deslocamentoCarrinhoDeBebe.
  ///
  /// In pt, this message translates to:
  /// **'Carrinho de bebê'**
  String get deslocamentoCarrinhoDeBebe;

  /// No description provided for @evitarDegraus.
  ///
  /// In pt, this message translates to:
  /// **'Degraus'**
  String get evitarDegraus;

  /// No description provided for @evitarBloqueios.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueios'**
  String get evitarBloqueios;

  /// No description provided for @evitarFaltaDeRampa.
  ///
  /// In pt, this message translates to:
  /// **'Falta de rampa'**
  String get evitarFaltaDeRampa;

  /// No description provided for @evitarPisoIrregular.
  ///
  /// In pt, this message translates to:
  /// **'Piso irregular'**
  String get evitarPisoIrregular;

  /// No description provided for @evitarSemInformacao.
  ///
  /// In pt, this message translates to:
  /// **'Trechos sem informação'**
  String get evitarSemInformacao;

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

  /// No description provided for @percursoTitulo.
  ///
  /// In pt, this message translates to:
  /// **'{origem} → {destino}'**
  String percursoTitulo(String origem, String destino);

  /// No description provided for @percursoTituloSemantica.
  ///
  /// In pt, this message translates to:
  /// **'De {origem} para {destino}'**
  String percursoTituloSemantica(String origem, String destino);

  /// No description provided for @percursoEvitar.
  ///
  /// In pt, this message translates to:
  /// **'evitar {lista}'**
  String percursoEvitar(String lista);

  /// No description provided for @percursoNadaAEvitar.
  ///
  /// In pt, this message translates to:
  /// **'nada marcado para evitar'**
  String get percursoNadaAEvitar;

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

  /// No description provided for @percursoBarreiras.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{sem barreiras} =1{1 barreira} other{{quantidade} barreiras}}'**
  String percursoBarreiras(int quantidade);

  /// No description provided for @percursoSemConfirmacao.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade} sem confirmação'**
  String percursoSemConfirmacao(int quantidade);

  /// No description provided for @percursoSemConfirmacaoSemantica.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{1 trecho sem confirmação} other{{quantidade} trechos sem confirmação}}'**
  String percursoSemConfirmacaoSemantica(int quantidade);

  /// No description provided for @percursoMapaSemantica.
  ///
  /// In pt, this message translates to:
  /// **'Mapa do caminho {nome}. Os mesmos trechos estão na lista abaixo.'**
  String percursoMapaSemantica(String nome);

  /// No description provided for @percursoPerfilVazio.
  ///
  /// In pt, this message translates to:
  /// **'Você não marcou nada para evitar, então nenhum trecho aparece como barreira.'**
  String get percursoPerfilVazio;

  /// No description provided for @percursoVisto.
  ///
  /// In pt, this message translates to:
  /// **'visto em {data}'**
  String percursoVisto(String data);

  /// No description provided for @percursoUltimoRegistro.
  ///
  /// In pt, this message translates to:
  /// **'último registro em {data}'**
  String percursoUltimoRegistro(String data);

  /// No description provided for @percursoNinguemRegistrou.
  ///
  /// In pt, this message translates to:
  /// **'ninguém registrou ainda'**
  String get percursoNinguemRegistrou;

  /// No description provided for @percursoHistorico.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get percursoHistorico;

  /// No description provided for @percursoTrechoDica.
  ///
  /// In pt, this message translates to:
  /// **'ver histórico e registrar'**
  String get percursoTrechoDica;

  /// No description provided for @percursoRegistrar.
  ///
  /// In pt, this message translates to:
  /// **'Registrar o que encontrei'**
  String get percursoRegistrar;

  /// No description provided for @percursoQualTrecho.
  ///
  /// In pt, this message translates to:
  /// **'Em qual trecho?'**
  String get percursoQualTrecho;

  /// No description provided for @observacaoRegistrada.
  ///
  /// In pt, this message translates to:
  /// **'Observação registrada. Status atualizado.'**
  String get observacaoRegistrada;

  /// No description provided for @registrarTitulo.
  ///
  /// In pt, this message translates to:
  /// **'O que você encontrou?'**
  String get registrarTitulo;

  /// No description provided for @registrarStatus.
  ///
  /// In pt, this message translates to:
  /// **'{status}: último registro {tempo}'**
  String registrarStatus(String status, String tempo);

  /// No description provided for @registrarStatusMotivos.
  ///
  /// In pt, this message translates to:
  /// **'{status} ({motivos}): último registro {tempo}'**
  String registrarStatusMotivos(String status, String motivos, String tempo);

  /// No description provided for @registrarStatusSemRegistro.
  ///
  /// In pt, this message translates to:
  /// **'{status}: ninguém registrou ainda'**
  String registrarStatusSemRegistro(String status);

  /// No description provided for @registrarJaPreenchido.
  ///
  /// In pt, this message translates to:
  /// **'Já vem com o último registro. Mude só o que estiver diferente.'**
  String get registrarJaPreenchido;

  /// No description provided for @registrarInstrucao.
  ///
  /// In pt, this message translates to:
  /// **'Conte como o trecho está agora.'**
  String get registrarInstrucao;

  /// No description provided for @registrarPrivacidade.
  ///
  /// In pt, this message translates to:
  /// **'Data e local entram sozinhos. Seu nome não aparece, e o registro antigo continua no histórico.'**
  String get registrarPrivacidade;

  /// No description provided for @perguntaRampa.
  ///
  /// In pt, this message translates to:
  /// **'Tem rampa?'**
  String get perguntaRampa;

  /// No description provided for @perguntaBloqueio.
  ///
  /// In pt, this message translates to:
  /// **'Está bloqueado?'**
  String get perguntaBloqueio;

  /// No description provided for @perguntaDegrau.
  ///
  /// In pt, this message translates to:
  /// **'Tem degrau?'**
  String get perguntaDegrau;

  /// No description provided for @perguntaPiso.
  ///
  /// In pt, this message translates to:
  /// **'Como está o piso?'**
  String get perguntaPiso;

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
  /// **'Ex.: rachadura no meio, dá para passar com cuidado.'**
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

  /// No description provided for @historicoCarregando.
  ///
  /// In pt, this message translates to:
  /// **'Carregando histórico'**
  String get historicoCarregando;

  /// No description provided for @historicoSemObstaculos.
  ///
  /// In pt, this message translates to:
  /// **'Sem obstáculos'**
  String get historicoSemObstaculos;

  /// No description provided for @dataHora.
  ///
  /// In pt, this message translates to:
  /// **'{data} às {hora}'**
  String dataHora(String data, String hora);

  /// No description provided for @dataHoraCurta.
  ///
  /// In pt, this message translates to:
  /// **'{data} · {hora}'**
  String dataHoraCurta(String data, String hora);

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

  /// No description provided for @tempoMeses.
  ///
  /// In pt, this message translates to:
  /// **'há cerca de {meses} meses'**
  String tempoMeses(int meses);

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

  /// No description provided for @listaE.
  ///
  /// In pt, this message translates to:
  /// **'{inicio} e {ultimo}'**
  String listaE(String inicio, String ultimo);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
