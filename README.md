# Tarefas automatizadas com Lambda Function e S3

**Objetivo:** consolidar conhecimentos em automações com Lambda e S3. O repositório contém scripts e anotações para executar a infraestrutura localmente com LocalStack e AWS CLI.

## Arquitetura

Resumo:

- Um **S3 bucket** `invoices-bucket` recebe uploads de notas fiscais.
- Um evento `s3:ObjectCreated:*` aciona uma **Lambda** (`ProcessS3Invoice`).
- A Lambda lê o evento e persiste metadados no **DynamoDB** (`InvoicesTable`).

## Pré-requisitos

- Docker & Docker Compose
- AWS CLI (v2) instalado
- zip
- bash

## Como executar (passo a passo)

1.  Clone o repositório:

```bash
git clone <[seu-repo-url](https://github.com/AlvesJuliaZenitsu/awsfoudations-localstackawscli)>
cd bootcamp-tarefas-automatizadas
```

2. Inicie o LocalStack:

```bash
docker compose up -d
```

3. Exportar variáveis de ambiente:

```bash
source infra/awscli-config.sh
```

4. Criar recursos (S3, DynamoDB, Lambda e vincular a notificação):

```bash
bash scripts/create-resources.sh
```

5. Testar o fluxo (fazer upload que dispara a Lambda):

```bash
bash examples/upload-example.sh
```

6. Ver resultado no DynamoDB:

```bash
aws --endpoint-url=${LOCALSTACK_ENDPOINT-http://localhost:4566} dynamodb scan --table-name InvoicesTable
```

7. Para atualizar o código da Lambda:

```bash
bash scripts/deploy-lambda.sh
```

8. Limpeza:

```bash
bash scripts/cleanup.sh
docker compose down
```

## Observações e dicas

No ambiente AWS real será necessário criar uma **IAM Role** para a Lambda com permissão dynamodb:PutItem e outras permissões adequadas. No LocalStack usamos um role arn genérico.

Para debug use docker logs localstack -f.

Todos os comandos aws nos scripts apontam para o LocalStack com --endpoint-url. Ao migrar para AWS real, remova essa opção e ajuste ARNs/roles.
