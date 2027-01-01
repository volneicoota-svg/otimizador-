# EXTREME PERFORMANCE — REDLINE EDITION

Aplicativo desktop Windows x64 em C# / WPF (.NET 10), com identidade visual premium em preto, grafite e vermelho, navegação por módulos, telemetria, diagnósticos e manutenção controlada.

## Direção do produto

- Windows 10 e 11 x64, com detecção de recursos e compatibilidade antes de aplicar ajustes.
- Modos de otimização automática e manual, com perfis de jogos e recuperação.
- Métricas reais sempre que fornecidas pelo Windows, driver ou sensores compatíveis; dados ausentes aparecem como N/D.
- Confirmação antes de ações sensíveis, registro das operações e backup/restauração quando tecnicamente possível.
- Não promete FPS, ping ou ganhos universais: resultados dependem do hardware, drivers, jogo e cenário.

## Funcionalidades presentes na base

- Monitoramento de CPU/RAM, tráfego de rede agregado, IPv4, gateway e espaço livre por unidade.
- Identificação de CPU, GPU e driver via Windows WMI/CIM.
- Sensores compatíveis de CPU/GPU via LibreHardwareMonitor.
- Diagnósticos SFC (/verifyonly), DISM (/ScanHealth) e CHKDSK (/scan).
- Diagnóstico de rede: ping, perda, RTT, DNS, adaptadores, rota e parâmetros TCP.
- Limpeza de cache DNS e temporários de usuário, mediante confirmação.
- Plano de energia com salvamento e restauração do plano original.
- Gerenciamento de entradas Run de inicialização com backup e restauração individual.
- Ajuste temporário de prioridade High, nunca Realtime, com restauração ao fechar.
- Ferramentas de diagnóstico FiveM.
- Benchmark sintético multi-thread de CPU e teste temporário de disco.
- Logs locais, backups e ponto de restauração quando suportado pelo Windows.

## Segurança

- Não desativa Defender, Firewall, UAC, Windows Update, serviços essenciais ou proteções anti-cheat.
- Não encerra processos automaticamente.
- Não aplica overclock, undervolt, alterações de BIOS/UEFI ou tensão.
- Diagnósticos de integridade permanecem em modo de verificação; não reparam o Windows automaticamente.
- Limpeza de arquivos temporários é identificada como não reversível.
- Alterações de energia e inicialização devem manter mecanismos de backup/restauração.

## Compilação e validação

O GitHub Actions recompõe o pacote-fonte, aplica as alterações visuais, restaura dependências .NET 10 e publica um executável single-file self-contained para Windows x64.

O executável só deve ser considerado validado quando o workflow terminar com conclusão success, o artefato puder ser baixado e os testes de execução no Windows forem concluídos. A compilação isolada não substitui testes em Windows 10 e Windows 11 reais.
