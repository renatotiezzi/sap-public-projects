@EndUserText.label: 'Os oito objetos: fechar o caso'
define abstract entity ZA_AIG_FECHAR_CASO
{
  @EndUserText.label: 'Classificacao (E, F, T, P, S)'
  Classificacao : abap.char(1);
  @EndUserText.label: 'Nota'
  Nota          : abap.char(255);
  @EndUserText.label: 'Dono da pendencia'
  Dono          : abap.char(12);
  @EndUserText.label: 'Prazo da pendencia'
  Prazo         : abap.dats;
}
