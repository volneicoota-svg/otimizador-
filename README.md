# EXTREME PERFORMANCE

Aplicativo desktop Windows x64 em C# / WPF (.NET 10), com dashboard grafite/preto e acentos laranja, navegação por módulos, telemetria, diagnósticos e manutenção controlada.

## Compilar e baixar o EXE pelo GitHub

1. Abra a aba **Actions** deste repositório.
2. Selecione **Build Windows EXE**.
3. Use **Run workflow** para iniciar manualmente ou aguarde a execução após uma alteração na branch `main`.
4. Quando terminar com sucesso, abra a execução e baixe o artefato **ExtremePerformance-win-x64**.
5. O ZIP do artefato contém `ExtremePerformance.exe`, publicado como single-file e self-contained para Windows x64.

A compilação é feita em um runner Windows do GitHub Actions com .NET 10 SDK. Só considere o executável validado quando o workflow terminar com conclusão `success` e o artefato puder ser baixado.

## Interface principal 1.2.0

O dashboard foi redesenhado para seguir a referência visual aprovada: cabeçalho com marca e monitoramento, menu lateral com ícones, cinco cartões superiores (CPU, GPU, RAM, disco e internet), gráficos sparkline, indicadores circulares, painel de temperatura, tráfego de rede, espaço em disco, módulos rápidos, benchmark, perfis e informações do sistema.

Os valores visíveis vêm do Windows ou de sensores/driver compatíveis. Quando um sensor não fornece leitura, a interface mostra `N/D`; não inventa temperatura, clock, FPS, ping nem percentual de GPU.

## Funcionalidades presentes no código

- Monitoramento de CPU/RAM, tráfego de rede agregado, IPv4, gateway e espaço livre por unidade.
- Identificação de CPU, GPU e driver via Windows WMI/CIM.
- Sensores compatíveis de CPU/GPU via LibreHardwareMonitor.
- Diagnósticos SFC (`/verifyonly`), DISM (`/ScanHealth`) e CHKDSK (`/scan`).
- Diagnóstico de rede: ping, perda, RTT, DNS, adaptadores, rota e parâmetros TCP.
- Limpeza de cache DNS e temporários de usuário, mediante confirmação.
- Plano de energia Alto desempenho/Equilibrado com salvamento e restauração do plano original.
- Gerenciamento de entradas Run de inicialização com backup e restauração individual.
- Ajuste temporário de prioridade High, nunca Realtime, com restauração ao fechar.
- Ferramentas de diagnóstico FiveM.
- Benchmark sintético multi-thread de CPU e teste temporário de disco.
- Logs locais, backups e ponto de restauração quando suportado pelo Windows.

## Limites conhecidos

- O índice do dashboard é uma heurística local baseada em carga de CPU, RAM, espaço livre e temperaturas disponíveis; não é benchmark nem certificação de saúde.
- O botão **OTIMIZAR TUDO** pede confirmação e executa apenas o conjunto descrito na tela: tenta ponto de restauração, salva e ativa Alto desempenho, e limpa a pasta TEMP do usuário. O plano de Alto desempenho pode elevar consumo e temperatura.
- Sensores de temperatura, clock e carga de GPU dependem do hardware, dos drivers e permissões. A ausência de leitura aparece como `N/D`.
- Overclock/undervolt, alterações de BIOS/UEFI, tuning avançado de TCP/MTU/RSS, DPC/ISR, ETW e configurações proprietárias do driver NVIDIA/AMD não são aplicados automaticamente.
- O programa não garante aumento de FPS, ping ou velocidade contratada da internet; ele mede e ajuda a localizar gargalos.
- A criação de ponto de restauração depende de a Proteção do Sistema estar habilitada e das políticas do Windows.
- Windows 11 é o alvo recomendado. Em Windows 10, a compatibilidade do .NET 10 depende da edição/versão do sistema.

## Segurança

- Não desativa Defender, firewall, Windows Update, UAC ou serviços essenciais.
- Não encerra processos automaticamente.
- As mudanças de plano de energia e inicialização têm backup/restauração.
- Diagnósticos de integridade são somente verificação; não reparam automaticamente.

Dados locais: `%ProgramData%\\ExtremePerformance\\`.
