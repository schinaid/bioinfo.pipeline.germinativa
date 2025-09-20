FROM ubuntu:22.04

# Variável de ambiente
ENV LOCAL_PATH=/home/pipeline/PGBI0AGMAV

# Instala dependências
RUN apt-get update && apt-get install -y --no-install-recommends \
    wget unzip bwa curl samtools openjdk-11-jre python3 python3-pip fastqc \
    && rm -rf /var/lib/apt/lists/*

# Instala gdown para Google Drive
RUN pip3 install --no-cache-dir gdown

# Criação de pastas
RUN mkdir -p $LOCAL_PATH/dados/bam \
    && mkdir -p $LOCAL_PATH/dados/fastq \
    && mkdir -p $LOCAL_PATH/dados/vcf \
    && mkdir -p $LOCAL_PATH/referencia/hg19 \
    && mkdir -p $LOCAL_PATH/referencia/hg38

# Download FASTQs via Google Drive
RUN gdown --id 132od6lOgQNVIaWT_OgjvQ5WDt5gwoWAY -O $LOCAL_PATH/dados/fastq/cap-ngse-a-2019_S1_L001_R1_001.fastq && \
    gdown --id 1pTrYUTjRIRk_x5WJ5AxQiMDVmwubN-wX -O $LOCAL_PATH/dados/fastq/cap-ngse-a-2019_S1_L001_R2_001.fastq

# Rodar FastQC
RUN fastqc $LOCAL_PATH/dados/fastq/cap-ngse-a-2019_S1_L001_R1_001.fastq \
           $LOCAL_PATH/dados/fastq/cap-ngse-a-2019_S1_L001_R2_001.fastq \
           --outdir $LOCAL_PATH/dados/fastq

# Baixar GATK e Picard
RUN wget -q https://github.com/broadinstitute/gatk/releases/download/4.1.8.1/gatk-4.1.8.1.zip && \
    unzip -q gatk-4.1.8.1.zip && rm gatk-4.1.8.1.zip

RUN wget https://github.com/broadinstitute/picard/releases/download/2.24.2/picard.jar

# Baixar genoma hg19 (exemplo chr8)
RUN curl -s "https://hgdownload.soe.ucsc.edu/goldenPath/hg19/chromosomes/chr8.fa.gz" | gunzip -c > $LOCAL_PATH/referencia/hg19/hg19.fasta

# Indexação BWA, Samtools, Picard
RUN bwa index -a bwtsw $LOCAL_PATH/referencia/hg19/hg19.fasta
RUN samtools faidx $LOCAL_PATH/referencia/hg19/hg19.fasta
RUN java -jar picard.jar CreateSequenceDictionary REFERENCE=$LOCAL_PATH/referencia/hg19/hg19.fasta OUTPUT=$LOCAL_PATH/referencia/hg19/hg19.dict

# Copiar scripts bash
COPY verificar_genoma.sh $LOCAL_PATH/verificar_genoma.sh
COPY regiao_especifica.sh $LOCAL_PATH/regiao_especifica.sh

# Permissões
RUN chmod +x $LOCAL_PATH/verificar_genoma.sh
RUN chmod +x $LOCAL_PATH/regiao_especifica.sh

# Executar scripts de verificação e teste de região
RUN bash $LOCAL_PATH/verificar_genoma.sh || true
RUN bash $LOCAL_PATH/regiao_especifica.sh || true

