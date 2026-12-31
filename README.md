# EXTREME PERFORMANCE

Aplicativo desktop para Windows 10/11 x64, desenvolvido em C# / WPF (.NET 10). Interface escura grafite com acentos laranja, monitoramento em tempo real e ferramentas de diagnóstico/manutenção.

## Compilação pelo GitHub Actions

1. Abra a aba **Actions** deste repositório.
2. Selecione **Build Windows EXE**.
3. Clique em **Run workflow** (ou aguarde a execução automática após um push).
4. Quando a execução terminar, abra o resultado e baixe o artefato **ExtremePerformance-win-x64**.
5. O ZIP do artefato contém `ExtremePerformance.exe`, publicado como single-file e self-contained.

A compilação usa um runner Windows e .NET 10 SDK. O aplicativo deve ser executado em Windows x64.

## Compilação local

Extraia os arquivos do projeto para uma pasta. Execute `COMEÇAR_AQUI.bat`. É necessário ter o .NET 10 SDK x64 instalado e acesso à internet para restaurar o pacote LibreHardwareMonitor.

## Funcionalidades implementadas no código desta versão

- Interface WPF com tema escuro/laranja e navegação por módulos.
- Leituras de CPU e RAM por APIs do Windows.
- Tráfego agregado de rede, endereço IPv4, gateway e espaço livre da unidade de sistema.
- Consulta de GPU/driver via WMI/CIM e sensores compatíveis via LibreHardwareMonitor.
- Diagnósticos SFC (/verifyonly), DISM (/ScanHealth) e CHKDSK (/scan).
- Diagnósticos de ping, perda de pacotes, RTT, jitter aproximado, adaptadores, DNS e rota.
- Limpeza do cache DNS e limpeza moderada da pasta TEMP do usuário.
- Gerenciamento de entradas de inicialização nas chaves Run com backup/restauração.
- Perfis de energia Alto desempenho/Equilibrado com restauração do plano original salvo.
- Criação de ponto de restauração do Windows quando suportada e habilitada.
- Ajuste temporário de prioridade de processo para Alta, com restauração ao fechar.
- Ferramentas de diagnóstico FiveM.
- Benchmark sintético multi-thread de CPU e teste temporário de leitura/gravação de disco.
- Logs e estado/backups em %ProgramData%\ExtremePerformance.

## Limites conhecidos

Este projeto não promete FPS, ping ou velocidade de internet específicos. Sensores de temperatura, clocks e uso de GPU variam por hardware/driver e podem não estar disponíveis. Overclock/undervolt, alterações de BIOS, ajustes avançados de interrupções/DPC/ISR e tweaks arbitrários de TCP não são aplicados automaticamente.

O aplicativo não desativa Defender, firewall, Windows Update, UAC nem serviços essenciais. Diagnósticos SFC/DISM são executados em modo de verificação, sem reparo automático. Ações que alteram plano de energia ou inicialização registram cópias para restauração.

**Estado honesto:** o repositório contém a implementação funcional disponível nesta versão e a automação de compilação. A compilação Windows ainda precisa concluir com sucesso no GitHub Actions antes de o EXE ser considerado validado. Recursos não implementados estão listados em `FEATURES_AND_SCOPE.txt`.

## Segurança

- Nenhum serviço essencial é desativado automaticamente.
- O aplicativo não desativa Defender, firewall, Windows Update ou UAC.
- A limpeza atua apenas na pasta TEMP do usuário atual; arquivos em uso são ignorados.
- O backup de inicialização e plano de energia é gravado antes de alterar essas configurações.
- Diagnósticos de integridade são somente leitura.

## Versão

Projeto 1.1.0. O runner Windows do GitHub Actions é a validação de compilação reproduzível.
