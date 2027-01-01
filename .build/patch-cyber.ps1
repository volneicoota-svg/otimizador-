$ErrorActionPreference = 'Stop'
$nl=[Environment]::NewLine
function ReplaceOnce($Path, $Old, $New) {
  $s = [IO.File]::ReadAllText($Path)
  $cr=[char]13; $lf=[char]10; $pair=$cr.ToString()+$lf.ToString()
  $s=$s.Replace($pair,$lf.ToString()); $Old=$Old.Replace($pair,$lf.ToString()); $New=$New.Replace($pair,$lf.ToString())
  if (-not $s.Contains($Old)) { $preview=$Old.Substring(0,[Math]::Min(100,$Old.Length)); throw "Anchor missing: $Path :: $preview" }
  [IO.File]::WriteAllText($Path, $s.Replace($Old,$New), [Text.UTF8Encoding]::new($false))
}
$root='src'; $main=Join-Path $root 'MainWindow.xaml.cs'
$app=@'
<Application x:Class="ExtremePerformance.App" xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" StartupUri="MainWindow.xaml">
 <Application.Resources>
  <Color x:Key="AccentColor">#00D9FF</Color><SolidColorBrush x:Key="Accent" Color="{StaticResource AccentColor}"/>
  <SolidColorBrush x:Key="Background" Color="#070B13"/><SolidColorBrush x:Key="Panel" Color="#0D1522"/><SolidColorBrush x:Key="PanelAlt" Color="#111E2D"/><SolidColorBrush x:Key="Line" Color="#1D3448"/>
  <SolidColorBrush x:Key="MainText" Color="#EAF7FF"/><SolidColorBrush x:Key="MutedText" Color="#8AA6BC"/><SolidColorBrush x:Key="Green" Color="#39F4BF"/><SolidColorBrush x:Key="Yellow" Color="#FFD166"/><SolidColorBrush x:Key="Red" Color="#FF5F86"/>
  <Style TargetType="Button"><Setter Property="Foreground" Value="#EAF7FF"/><Setter Property="Background" Value="#111E2D"/><Setter Property="BorderBrush" Value="#24435A"/><Setter Property="BorderThickness" Value="1"/><Setter Property="Padding" Value="12,8"/><Setter Property="FontFamily" Value="Segoe UI"/><Setter Property="FontWeight" Value="SemiBold"/><Setter Property="Cursor" Value="Hand"/>
   <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="Surface" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="7" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="{TemplateBinding VerticalContentAlignment}"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Surface" Property="Background" Value="#142A3D"/><Setter TargetName="Surface" Property="BorderBrush" Value="#00AFCF"/></Trigger><Trigger Property="IsPressed" Value="True"><Setter TargetName="Surface" Property="Background" Value="#18354B"/></Trigger><Trigger Property="IsEnabled" Value="False"><Setter TargetName="Surface" Property="Opacity" Value="0.45"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
  </Style>
 </Application.Resources>
</Application>
'@
[IO.File]::WriteAllText((Join-Path $root 'App.xaml'),$app,[Text.UTF8Encoding]::new($false))
$s=[IO.File]::ReadAllText($main)
$colors=@{'#FF8A00'='#00D9FF';'#090B0F'='#070B13';'#121720'='#0D1522';'#171F2A'='#111E2D';'#2A3543'='#1D3448';'#F2F5F8'='#EAF7FF';'#8E9AAA'='#8AA6BC';'#39D98A'='#39F4BF';'#F4C152'='#FFD166';'#F06B6B'='#FF5F86';'#2A1B0A'='#0B2B3A';'#F18A16'='#00D9FF';'#0B0E13'='#080E19';'#252C36'='#1D3348';'#0D1219'='#091321';'#793D0B'='#15516A';'#171A20'='#121B2A';'#0B0F15'='#070E19';'#0B1016'='#080F1A';'#252D38'='#1A2B3C';'#282F3A'='#1A2B3C';'#303A47'='#24435A'}
foreach($k in $colors.Keys){$s=$s.Replace($k,$colors[$k])}
[IO.File]::WriteAllText($main,$s,[Text.UTF8Encoding]::new($false))
ReplaceOnce $main '    private SystemSnapshot? _lastSnapshot;' ("    private SystemSnapshot? _lastSnapshot;" + $nl + "    private CheckBox? _autoPowerPlan, _autoRestorePoint, _autoCleanTemp;")
ReplaceOnce $main 'Child = new TextBlock { Text = "🚀", FontSize = 25' 'Child = new TextBlock { Text = "⟡", FontSize = 27'
ReplaceOnce $main 'ADVANCED WINDOWS OPTIMIZATION SUITE  •  BUILD 1.2' 'CYBER GAMING OPTIMIZATION  •  WINDOWS X64'
ReplaceOnce $main 'MONITORAMENTO ATIVO' 'SYSTEM TELEMETRY ONLINE'
ReplaceOnce $main 'logoStack.Children.Add(new TextBlock { Text = "EP", Foreground = Accent, FontSize = 33' 'logoStack.Children.Add(new TextBlock { Text = "⟡", Foreground = Accent, FontSize = 37'
ReplaceOnce $main 'Mais FPS. Mais estabilidade.' 'Performance real. Controle total.'
ReplaceOnce $main 'v1.2.0  •  Windows x64' 'CYBER EDITION  •  WINDOWS X64'
$oldNav=@'
            ("⌂", "Início", "Painel principal"),
            ("✦", "Otimizações", "Energia e perfis"),
'@
$newNav=@'
            ("⌂", "Visão geral", "Painel principal"),
            ("⟡", "Auto Optimization", "Otimização automática"),
            ("⌘", "Manual Tuning", "Otimização manual"),
'@
ReplaceOnce $main $oldNav $newNav
ReplaceOnce $main '            case "Painel principal": ShowDashboard(); break;' ('            case "Painel principal": ShowDashboard(); break;' + $nl + '            case "Otimização automática": ShowAutomaticOptimization(); break;' + $nl + '            case "Otimização manual": ShowManualOptimization(); break;')
ReplaceOnce $main 'var optimizeAll = AsyncAction("🚀  OTIMIZAR TUDO", RunSafeOptimizationBundleAsync, true);' 'var optimizeAll = AsyncAction("⟡  AUTO OPTIMIZATION", RunSafeOptimizationBundleAsync, true);'
ReplaceOnce $main 'quickGrid.Children.Add(QuickModule("⊞", "Otimização\nWindows", "Energia e perfis", BrushFrom("#18A9FF")));' 'quickGrid.Children.Add(QuickModule("⟡", "Auto\nOptimization", "Otimização automática", BrushFrom("#00D9FF")));'
ReplaceOnce $main 'quickGrid.Children.Add(QuickModule("🎮", "Modo Gaming\n(Alto FPS)", "Modo gamer", BrushFrom("#B3C2D5")));' 'quickGrid.Children.Add(QuickModule("⌘", "Manual\nTuning", "Otimização manual", BrushFrom("#9B6BFF")));'
$oldBundle=@'
    private async Task RunSafeOptimizationBundleAsync()
    {
        var confirm = MessageBox.Show(this,
            "O pacote executará somente ações explícitas e registradas: tentará criar um ponto de restauração, salvará o plano atual e ativará Alto desempenho, e limpará arquivos temporários do usuário (arquivos em uso serão ignorados). O plano Alto desempenho pode aumentar consumo e temperatura. Nenhum serviço, antivírus, firewall ou Windows Update será desativado. Continuar?",
            "Confirmar OTIMIZAR TUDO", MessageBoxButton.YesNo, MessageBoxImage.Warning);
        if (confirm != MessageBoxResult.Yes) return;
        var notes = new List<string>();
        try { notes.Add(await _optimizer.CreateRestorePointAsync()); }
        catch (Exception ex) { notes.Add("Ponto de restauração não criado: " + ex.Message); }
        notes.Add("Plano aplicado: " + await _optimizer.SetPowerPlanAsync(true));
        notes.Add($"Arquivos/itens temporários removidos: {_optimizer.CleanUserTemp()}");
        AppLogger.Write("Pacote OTIMIZAR TUDO concluído com ações seguras e registradas.");
        AppendOutput(string.Join(Environment.NewLine, notes));
        RefreshDashboardSystemInfo();
        MessageBox.Show(this, string.Join(Environment.NewLine + Environment.NewLine, notes), "EXTREME PERFORMANCE", MessageBoxButton.OK, MessageBoxImage.Information);
    }

'@
$newBundle=@'
    private Task RunSafeOptimizationBundleAsync()
    {
        Navigate("Otimização automática");
        return Task.CompletedTask;
    }

'@
ReplaceOnce $main $oldBundle $newBundle
$methods=@'
    private void ShowAutomaticOptimization()
    {
        var stack=PageStack(); var hero=Card("AUTO OPTIMIZATION ENGINE","Fluxo guiado com confirmação. O programa executa apenas as ações selecionadas.");
        Add(hero,Value("GAMING PERFORMANCE PROFILE",18));
        Add(hero,Label("Em notebooks, Alto desempenho pode aumentar consumo, ruído e temperatura."));
        var options=Card("AÇÕES DO PERFIL","Selecione os ajustes que deseja autorizar.");
        _autoRestorePoint=new CheckBox{Content="Tentar criar ponto de restauração",IsChecked=true,Foreground=MainText,Margin=new Thickness(0,5,0,8),FontSize=12};
        _autoPowerPlan=new CheckBox{Content="Salvar plano atual e ativar Alto desempenho",IsChecked=true,Foreground=MainText,Margin=new Thickness(0,5,0,8),FontSize=12};
        _autoCleanTemp=new CheckBox{Content="Limpar TEMP do usuário (não reversível)",IsChecked=false,Foreground=MainText,Margin=new Thickness(0,5,0,8),FontSize=12};
        Add(options,_autoRestorePoint);Add(options,_autoPowerPlan);Add(options,_autoCleanTemp);
        Add(options,AsyncAction("EXECUTAR PERFIL AUTOMÁTICO",RunAutomaticOptimizationAsync,true));
        var safe=Card("PROTEÇÕES PRESERVADAS","Não desativa Defender, Firewall, UAC, Windows Update, serviços essenciais ou anti-cheat. Não aplica overclock/undervolt nem promete FPS fixo.");
        Add(safe,Label("A limpeza é opcional e atua somente na TEMP do usuário. Arquivos em uso são ignorados."));
        var output=Card("EXECUTION REPORT");Add(output,OutputBox("Aguardando execução do perfil."));
        stack.Children.Add(hero);stack.Children.Add(options);stack.Children.Add(safe);stack.Children.Add(output);
        SetPage("Otimização automática","Um fluxo simples, explicado e controlado para otimizar o computador.",stack);
    }

    private async Task RunAutomaticOptimizationAsync()
    {
        bool restore=_autoRestorePoint?.IsChecked==true, power=_autoPowerPlan?.IsChecked==true, clean=_autoCleanTemp?.IsChecked==true;
        if(!restore&&!power&&!clean)throw new InvalidOperationException("Selecione ao menos uma ação.");
        var list=new List<string>();if(restore)list.Add("Criar ponto de restauração");if(power)list.Add("Ativar Alto desempenho (pode elevar temperatura e consumo)");if(clean)list.Add("Limpar TEMP do usuário (não reversível)");
        var ask=MessageBox.Show(this,"Serão executadas somente estas ações:\n\n"+string.Join("\n",list)+"\n\nContinuar?","Confirmar perfil automático",MessageBoxButton.YesNo,MessageBoxImage.Warning);
        if(ask!=MessageBoxResult.Yes)return;
        var report=new List<string>();SetStatus("Aplicando perfil automático...");
        if(restore){try{report.Add("Ponto de restauração: "+await _optimizer.CreateRestorePointAsync());}catch(Exception ex){report.Add("Ponto de restauração: "+ex.Message);}}
        if(power){try{report.Add("Plano de energia: "+await _optimizer.SetPowerPlanAsync(true));}catch(Exception ex){report.Add("Plano não alterado: "+ex.Message);}}
        if(clean){try{report.Add("TEMP: "+_optimizer.CleanUserTemp()+" itens removidos.");}catch(Exception ex){report.Add("Limpeza: "+ex.Message);}}
        report.Add("Proteções do Windows e processos essenciais permaneceram intactos.");
        AppLogger.Write("Perfil automático: "+string.Join("; ",report));AppendOutput(string.Join(Environment.NewLine,report));SetStatus("Perfil automático concluído.");
        MessageBox.Show(this,string.Join(Environment.NewLine+Environment.NewLine,report),"EXTREME PERFORMANCE",MessageBoxButton.OK,MessageBoxImage.Information);
    }

    private void ShowManualOptimization()
    {
        var stack=PageStack();var energy=Card("POWER & PERFORMANCE","Controle individual dos planos de energia. O plano original é salvo antes da primeira alteração.");
        Add(energy,AsyncAction("Consultar plano atual",async()=>AppendOutput(await SystemMonitor.GetActivePowerPlanAsync())));
        Add(energy,AsyncAction("Ativar Alto desempenho",async()=>{var a=MessageBox.Show(this,"Alto desempenho pode elevar consumo, ruído e temperatura. Continuar?","Confirmar",MessageBoxButton.YesNo,MessageBoxImage.Warning);if(a==MessageBoxResult.Yes)AppendOutput(await _optimizer.SetPowerPlanAsync(true));},true));
        Add(energy,AsyncAction("Ativar Equilibrado",async()=>AppendOutput(await _optimizer.SetPowerPlanAsync(false))));
        Add(energy,AsyncAction("Restaurar plano original",async()=>AppendOutput(await _optimizer.RestorePowerPlanAsync())));
        var gaming=Card("WINDOWS GAMING SETTINGS","Abre opções nativas do Windows, sem forçar configurações globais de driver.");
        Add(gaming,Action("Preferência de GPU por aplicativo",()=>Process.Start(new ProcessStartInfo("ms-settings:display-graphics"){UseShellExecute=true}),true));
        Add(gaming,Action("Windows Game Mode",()=>Process.Start(new ProcessStartInfo("ms-settings:gaming-gamemode"){UseShellExecute=true})));
        Add(gaming,Action("Capturas em segundo plano",()=>Process.Start(new ProcessStartInfo("ms-settings:gaming-captures"){UseShellExecute=true})));
        var tools=Card("MANUAL SYSTEM TOOLS","Ações independentes e registradas.");
        Add(tools,AsyncAction("Limpar cache DNS",async()=>{var a=MessageBox.Show(this,"Limpar somente o cache DNS local?","Confirmar",MessageBoxButton.YesNo,MessageBoxImage.Question);if(a==MessageBoxResult.Yes)AppendOutput(await _optimizer.FlushDnsAsync());}));
        Add(tools,Action("Gerenciar inicialização",()=>Navigate("Inicialização")));
        Add(tools,Action("Limpeza seletiva de temporários",()=>Navigate("Manutenção")));
        Add(tools,Action("Prioridade do jogo",()=>Navigate("Modo gamer")));
        Add(tools,Action("Backup e restauração",()=>Navigate("Backup e recuperação")));
        var log=Card("OPERATION LOG");Add(log,OutputBox("As operações manuais aparecerão aqui."));
        stack.Children.Add(energy);stack.Children.Add(gaming);stack.Children.Add(tools);stack.Children.Add(log);
        SetPage("Otimização manual","Ajustes granulares, avisos de impacto e confirmação antes de cada alteração.",stack);
    }

'@
ReplaceOnce $main '    private void ShowPower()' ($methods+'    private void ShowPower()')
$p=Join-Path $root 'ExtremePerformance.csproj';$t=[IO.File]::ReadAllText($p).Replace('<Version>1.2.0</Version>','<Version>1.3.0</Version>').Replace('<FileVersion>1.2.0.0</FileVersion>','<FileVersion>1.3.0.0</FileVersion>');[IO.File]::WriteAllText($p,$t,[Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText((Join-Path $root 'README.md'),@'
# EXTREME PERFORMANCE 1.3.0 — CYBER GAMING EDITION

Aplicativo desktop WPF para Windows x64. Identidade cyber futurista em grafite, azul elétrico e violeta, com modos Automatic Optimization e Manual Tuning.

## Módulos
- Monitoramento de CPU/RAM, tráfego de rede e armazenamento.
- Sensores reais quando suportados; leituras ausentes são indicadas como N/D.
- Diagnósticos SFC, DISM e CHKDSK em modo de verificação.
- Diagnóstico de rede, ping, perda, RTT, DNS e rota.
- Plano de energia com salvamento/restauração; inicialização com backup; limpeza seletiva da TEMP.
- Modo gamer com prioridade High temporária e restauração.
- Diagnósticos FiveM, benchmark sintético de CPU/disco, logs e recuperação.

## Segurança
Não desativa Defender, Firewall, UAC, Windows Update, serviços essenciais ou anti-cheat. Não usa prioridade Realtime, não encerra processos automaticamente e não altera BIOS/UEFI, tensão, overclock ou driver. Limpeza de TEMP é opcional e não reversível. Benchmark sintético não equivale a FPS de jogo; ganhos dependem de hardware, drivers e cenário.

O GitHub Actions publica o EXE Windows x64 self-contained e um ZIP limpo do código-fonte.
'@,[Text.UTF8Encoding]::new($false))
Write-Host 'CYBER_EDITION_PATCH_OK'
