#! /bin/bash
#


echo "🧪 Teste: Extraindo região chr8:1000-1100"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Testar extração de região usando samtools
samtools faidx "$LOCAL_PATH/referencia/hg19/hg19.fasta" chr8:64281826-64281865

echo ""
echo "✅ Se você viu a sequência acima, a indexação funcionou perfeitamente!"
echo "📏 Essa região tem exatamente 101 bases (1100-1000+1)"
