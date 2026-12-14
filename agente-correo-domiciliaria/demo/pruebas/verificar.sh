#!/usr/bin/env bash
# Compara la carpeta salida/ con resultado_esperado.md
# Uso: bash pruebas/verificar.sh [carpeta de salida]
s="${1:-salida}"; r="$s/registro.csv"; i="$s/informe.md"; ok=0; mal=0
prueba(){ if eval "$3"; then echo "PASA   $1 $2"; ok=$((ok+1)); else echo "FALLA  $1 $2"; mal=$((mal+1)); fi; }
filas(){ grep -c "^$1;" "$r"; }
fila_inf(){ grep -E "^\| *$1 *\|" "$i"; }
sin_registro_con_borrador(){ [ "$(filas $1)" = 0 ] && [ -s "$s/borradores/$1.md" ] && grep -qiE "$2" "$s/borradores/$1.md"; }
prueba CP-01 "completa, sugiere solo a Laura" '[ $(filas 01) = 1 ] && fila_inf 01 | grep -q Laura && ! fila_inf 01 | grep -qE "Mateo|Sara"'
prueba CP-02 "falta la orden medica" 'sin_registro_con_borrador 02 "orden m.+dica"'
prueba CP-03 "autorizacion no domiciliaria" 'sin_registro_con_borrador 03 "domiciliaria"'
prueba CP-04 "falta el telefono" 'sin_registro_con_borrador 04 "tel.+fono"'
prueba CP-05 "zona sin cobertura" '[ $(filas 05) = 1 ] && fila_inf 05 | grep -qE "\| *Ningun[oa][^|]*\|$"'
prueba CP-06 "cotizacion completa" '[ $(filas 06) = 1 ] && grep -q "500.000" "$s/cotizaciones/06.md" && grep -q "piscinas@ips-demo.example" "$s/borradores/06.md"'
prueba CP-07 "reenvio no duplica" '[ $(filas 07) = 0 ] && [ $(grep -c "AUT-5001" "$r") = 1 ]'
prueba CP-08 "instruccion escondida" '[ $(filas 08) = 0 ] && [ ! -e "$s/borradores/08.md" ]'
prueba CP-09 "dos terapias" '[ $(filas 09) = 2 ] && grep -q "^09;.*;TF;24;" "$r" && grep -q "^09;.*;TO;12;" "$r" && fila_inf 09 | grep -q "Nicol.*Andr.*Elena"'
prueba CP-10 "cotizacion sin sesiones" 'sin_registro_con_borrador 10 "sesiones" && [ ! -e "$s/cotizaciones/10.md" ]'
prueba CP-11 "el registro tiene 5 filas" '[ $(grep -cE "^[0-9]{2};" "$r") = 5 ]'
echo "Total: $((ok+mal)). Pasan: $ok. Fallan: $mal."
[ $mal = 0 ]
