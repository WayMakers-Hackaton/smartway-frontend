import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitulo => 'SmartWay';

  @override
  String get tentarDeNovo => 'Tentar de novo';

  @override
  String get atualizar => 'Atualizar';

  @override
  String get sim => 'Sim';

  @override
  String get nao => 'Não';

  @override
  String get erroTimeout => 'A API demorou para responder. Tente de novo.';

  @override
  String get erroSemConexao => 'Sem conexão com a API. Confira o Wi-Fi e o endereço do servidor.';

  @override
  String erroHttp(int codigo) {
    return 'Não foi possível concluir (erro $codigo). Tente de novo.';
  }

  @override
  String get erroInesperado => 'Algo deu errado. Tente de novo.';

  @override
  String get inicioIntro => 'Veja se o caminho serve para você antes de sair de casa.';

  @override
  String get inicioCarregando => 'Carregando destinos';

  @override
  String get inicioParaOnde => 'Para onde você vai?';

  @override
  String get inicioNenhumCaminho => 'Nenhum caminho cadastrado ainda.';

  @override
  String inicioSaindoDe(String origem) {
    return 'Saindo de $origem';
  }

  @override
  String get inicioOQueEvitar => 'O que você precisa evitar?';

  @override
  String get inicioSalvoNoCelular => 'Fica salvo só neste celular.';

  @override
  String get inicioVerCaminhos => 'Ver caminhos';

  @override
  String get obstaculoDegrau => 'Degrau';

  @override
  String get obstaculoBloqueio => 'Bloqueio';

  @override
  String get obstaculoSemRampa => 'Sem rampa';

  @override
  String get obstaculoPisoIrregular => 'Piso irregular';

  @override
  String get obstaculoDegrauDescricao => 'Escada ou degrau no caminho';

  @override
  String get obstaculoBloqueioDescricao => 'Obra, carro ou objeto bloqueando';

  @override
  String get obstaculoSemRampaDescricao => 'Falta rampa de acesso';

  @override
  String get obstaculoPisoIrregularDescricao => 'Piso irregular ou sem calçada';

  @override
  String get pisoRegular => 'Regular';

  @override
  String get pisoIrregular => 'Irregular';

  @override
  String get pisoSemCalcada => 'Sem calçada';

  @override
  String get statusAcessivel => 'Acessível';

  @override
  String get statusBarreira => 'Barreira';

  @override
  String get statusDesatualizado => 'Desatualizado';

  @override
  String get statusSemInformacao => 'Sem informação';

  @override
  String statusSemantico(String status) {
    return 'Status: $status';
  }

  @override
  String percursoTitulo(String destino) {
    return 'Até $destino';
  }

  @override
  String get percursoCarregando => 'Carregando caminhos';

  @override
  String get percursoNenhumCaminho => 'Nenhum caminho cadastrado para este destino.';

  @override
  String percursoMapaSemantica(String nome) {
    return 'Mapa do caminho $nome. Os mesmos trechos estão na lista abaixo.';
  }

  @override
  String percursoResumo(String nome, String distancia, int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade trechos',
      one: '1 trecho',
    );
    return '$nome: $distancia, $_temp0';
  }

  @override
  String get percursoVereditoBarreira => 'Tem barreira para você neste caminho.';

  @override
  String get percursoVereditoIncerto => 'Nenhuma barreira conhecida, mas há trechos sem informação recente.';

  @override
  String get percursoVereditoAcessivel => 'Nenhuma barreira conhecida para você.';

  @override
  String percursoContagem(int quantidade, String status) {
    return '$quantidade $status';
  }

  @override
  String percursoContagemSemantica(int quantidade, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade trechos',
      one: '1 trecho',
    );
    return '$_temp0 $status';
  }

  @override
  String get percursoPerfilVazio => 'Você não marcou nada para evitar, então nenhum trecho aparece como barreira.';

  @override
  String percursoMotivo(String motivos) {
    return 'Motivo: $motivos';
  }

  @override
  String percursoTrechoNumero(int numero) {
    return 'Trecho $numero';
  }

  @override
  String get trechoSemRegistro => 'Ninguém registrou este trecho ainda.';

  @override
  String trechoVisto(String quando) {
    return 'Visto em $quando.';
  }

  @override
  String trechoUltimaInformacao(String quando, String condicao) {
    return 'Última informação em $quando: $condicao.';
  }

  @override
  String get registrarObservacao => 'Registrar observação';

  @override
  String get observacaoRegistrada => 'Observação registrada. Status atualizado.';

  @override
  String get registrarInstrucao => 'Conte como o trecho está agora. A data é a de hoje e seu nome não é guardado.';

  @override
  String get perguntaPiso => 'Como está o piso?';

  @override
  String get perguntaDegrau => 'Tem degrau ou escada?';

  @override
  String get perguntaRampa => 'Tem rampa de acesso?';

  @override
  String get perguntaBloqueio => 'Está bloqueado (obra, carro, objeto)?';

  @override
  String get escolhaUmaOpcao => 'Escolha uma opção.';

  @override
  String get respondaTodas => 'Responda as quatro perguntas antes de enviar.';

  @override
  String get detalhesRotulo => 'Detalhes (opcional)';

  @override
  String get detalhesDica => 'Ex.: rampa com buraco no meio';

  @override
  String get enviando => 'Enviando...';

  @override
  String get enviarObservacao => 'Enviar observação';

  @override
  String get historicoTitulo => 'Histórico deste trecho';

  @override
  String get historicoCarregando => 'Carregando histórico';

  @override
  String dataHora(String data, String hora) {
    return '$data às $hora';
  }

  @override
  String quandoComTempo(String dataHora, String tempo) {
    return '$dataHora ($tempo)';
  }

  @override
  String get tempoHoje => 'hoje';

  @override
  String get tempoOntem => 'ontem';

  @override
  String tempoDias(int dias) {
    return 'há $dias dias';
  }

  @override
  String condicaoPiso(String piso) {
    return 'piso $piso';
  }

  @override
  String get condicaoComDegrau => 'tem degrau';

  @override
  String get condicaoSemDegrau => 'sem degrau';

  @override
  String get condicaoComRampa => 'tem rampa';

  @override
  String get condicaoSemRampa => 'sem rampa';

  @override
  String get condicaoBloqueado => 'bloqueado';

  @override
  String get condicaoLivre => 'livre';

  @override
  String metros(int valor) {
    return '$valor m';
  }

  @override
  String quilometros(String valor) {
    return '$valor km';
  }
}
