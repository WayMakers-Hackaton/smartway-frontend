// ignore: unused_import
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
  String get erroTimeout => 'O servidor demorou para responder. Tente de novo.';

  @override
  String get erroSemConexao =>
      'Sem conexão com o servidor. Confira a internet e tente de novo.';

  @override
  String erroHttp(int codigo) {
    return 'Serviço indisponível no momento (erro $codigo). Tente de novo.';
  }

  @override
  String get erroInesperado => 'Algo deu errado. Tente de novo.';

  @override
  String get inicioTitulo => 'Para onde você vai?';

  @override
  String get inicioCarregando => 'Carregando destinos';

  @override
  String get inicioEscolhaDestino => 'Escolha o destino';

  @override
  String inicioDestinoSemantica(String destino) {
    return 'Destino: $destino. Toque para trocar.';
  }

  @override
  String get inicioNenhumCaminho => 'Nenhum caminho cadastrado ainda.';

  @override
  String inicioSaindoDe(String origem) {
    return 'Saindo de: $origem';
  }

  @override
  String get inicioMeDesloco => 'Eu me desloco de';

  @override
  String get inicioQueroEvitar => 'Quero evitar';

  @override
  String get inicioSalvo => 'Fica salvo para a próxima vez.';

  @override
  String get inicioVerCondicoes => 'Ver condições do caminho';

  @override
  String get deslocamentoCadeiraDeRodas => 'Cadeira de rodas';

  @override
  String get deslocamentoAndadorOuMuletas => 'Andador ou muletas';

  @override
  String get deslocamentoCarrinhoDeBebe => 'Carrinho de bebê';

  @override
  String get evitarDegraus => 'Degraus';

  @override
  String get evitarBloqueios => 'Bloqueios';

  @override
  String get evitarFaltaDeRampa => 'Falta de rampa';

  @override
  String get evitarPisoIrregular => 'Piso irregular';

  @override
  String get evitarSemInformacao => 'Trechos sem informação';

  @override
  String get obstaculoDegrau => 'Degrau';

  @override
  String get obstaculoBloqueio => 'Bloqueio';

  @override
  String get obstaculoSemRampa => 'Sem rampa';

  @override
  String get obstaculoPisoIrregular => 'Piso irregular';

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
  String percursoTitulo(String origem, String destino) {
    return '$origem → $destino';
  }

  @override
  String percursoTituloSemantica(String origem, String destino) {
    return 'De $origem para $destino';
  }

  @override
  String percursoEvitar(String lista) {
    return 'evitar $lista';
  }

  @override
  String get percursoNadaAEvitar => 'nada marcado para evitar';

  @override
  String get percursoCarregando => 'Carregando caminhos';

  @override
  String get percursoNenhumCaminho =>
      'Nenhum caminho cadastrado para este destino.';

  @override
  String percursoBarreiras(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade barreiras',
      one: '1 barreira',
      zero: 'sem barreiras',
    );
    return '$_temp0';
  }

  @override
  String percursoSemConfirmacao(int quantidade) {
    return '$quantidade sem confirmação';
  }

  @override
  String percursoSemConfirmacaoSemantica(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade trechos sem confirmação',
      one: '1 trecho sem confirmação',
    );
    return '$_temp0';
  }

  @override
  String percursoMapaSemantica(String nome) {
    return 'Mapa do caminho $nome. Os mesmos trechos estão na lista abaixo.';
  }

  @override
  String get percursoPerfilVazio =>
      'Você não marcou nada para evitar, então nenhum trecho aparece como barreira.';

  @override
  String percursoVisto(String data) {
    return 'visto em $data';
  }

  @override
  String percursoUltimoRegistro(String data) {
    return 'último registro em $data';
  }

  @override
  String get percursoNinguemRegistrou => 'ninguém registrou ainda';

  @override
  String get percursoHistorico => 'Histórico';

  @override
  String get percursoTrechoDica => 'ver histórico e registrar';

  @override
  String get percursoRegistrar => 'Registrar o que encontrei';

  @override
  String get percursoQualTrecho => 'Em qual trecho?';

  @override
  String get observacaoRegistrada =>
      'Observação registrada. Status atualizado.';

  @override
  String get registrarTitulo => 'O que você encontrou?';

  @override
  String registrarStatus(String status, String tempo) {
    return '$status: último registro $tempo';
  }

  @override
  String registrarStatusMotivos(String status, String motivos, String tempo) {
    return '$status ($motivos): último registro $tempo';
  }

  @override
  String registrarStatusSemRegistro(String status) {
    return '$status: ninguém registrou ainda';
  }

  @override
  String get registrarJaPreenchido =>
      'Já vem com o último registro. Mude só o que estiver diferente.';

  @override
  String get registrarInstrucao => 'Conte como o trecho está agora.';

  @override
  String get registrarPrivacidade =>
      'Data e local entram sozinhos. Seu nome não aparece, e o registro antigo continua no histórico.';

  @override
  String get perguntaRampa => 'Tem rampa?';

  @override
  String get perguntaBloqueio => 'Está bloqueado?';

  @override
  String get perguntaDegrau => 'Tem degrau?';

  @override
  String get perguntaPiso => 'Como está o piso?';

  @override
  String get escolhaUmaOpcao => 'Escolha uma opção.';

  @override
  String get respondaTodas => 'Responda as quatro perguntas antes de enviar.';

  @override
  String get detalhesRotulo => 'Detalhes (opcional)';

  @override
  String get detalhesDica =>
      'Ex.: rachadura no meio, dá para passar com cuidado.';

  @override
  String get enviando => 'Enviando...';

  @override
  String get enviarObservacao => 'Enviar observação';

  @override
  String get historicoCarregando => 'Carregando histórico';

  @override
  String get historicoSemObstaculos => 'Sem obstáculos';

  @override
  String dataHora(String data, String hora) {
    return '$data às $hora';
  }

  @override
  String dataHoraCurta(String data, String hora) {
    return '$data · $hora';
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
  String tempoMeses(int meses) {
    return 'há cerca de $meses meses';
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

  @override
  String listaE(String inicio, String ultimo) {
    return '$inicio e $ultimo';
  }
}
