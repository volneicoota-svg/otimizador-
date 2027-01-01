$ErrorActionPreference = 'Stop'
$nl=[Environment]::NewLine
function ReplaceOnce([string]$Path,[string]$Old,[string]$New) {
  $s=[IO.File]::ReadAllText($Path)
  $cr=[char]13; $lf=[char]10; $pair=$cr.ToString()+$lf.ToString()
  $s=$s.Replace($pair,$lf.ToString()); $Old=$Old.Replace($pair,$lf.ToString()); $New=$New.Replace($pair,$lf.ToString())
  if(-not $s.Contains($Old)){ $preview=$Old.Substring(0,[Math]::Min(90,$Old.Length)); throw "Anchor missing in $Path :: $preview" }
  [IO.File]::WriteAllText($Path,$s.Replace($Old,$New),[Text.UTF8Encoding]::new($false))
}
function ReplaceMethod([string]$Path,[string]$Start,[string]$Next,[string]$Replacement) {
  $s=[IO.File]::ReadAllText($Path); $a=$s.IndexOf($Start); if($a -lt 0){throw "Method start missing: $Start"}
  $b=$s.IndexOf($Next,$a+[Math]::Max(1,$Start.Length)); if($b -lt 0){throw "Next method missing: $Next"}
  $s=$s.Substring(0,$a)+$Replacement+$s.Substring($b)
  [IO.File]::WriteAllText($Path,$s,[Text.UTF8Encoding]::new($false))
}
$root='src';$main=Join-Path $root 'MainWindow.xaml.cs'
# Cohesive cyan / graphite cyber palette, with readable contrast.
$app=@'
<Application x:Class="ExtremePerformance.App" xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" StartupUri="MainWindow.xaml">
 <Application.Resources>
  <Color x:Key="AccentColor">#23D7F2</Color><SolidColorBrush x:Key="Accent" Color="{StaticResource AccentColor}"/>
  <SolidColorBrush x:Key="Background" Color="#080D16"/><SolidColorBrush x:Key="Panel" Color="#101927"/><SolidColorBrush x:Key="PanelAlt" Color="#142235"/><SolidColorBrush x:Key="Line" Color="#23384E"/>
  <SolidColorBrush x:Key="MainText" Color="#EFF7FF"/><SolidColorBrush x:Key="MutedText" Color="#9BAFC3"/><SolidColorBrush x:Key="Green" Color="#55D6A7"/><SolidColorBrush x:Key="Yellow" Color="#E8BD68"/><SolidColorBrush x:Key="Red" Color="#F07C89"/>
  <Style TargetType="Button"><Setter Property="Foreground" Value="#EFF7FF"/><Setter Property="Background" Value="#142235"/><Setter Property="BorderBrush" Value="#2B4660"/><Setter Property="BorderThickness" Value="1"/><Setter Property="Padding" Value="12,8"/><Setter Property="FontFamily" Value="Segoe UI"/><Setter Property="FontWeight" Value="SemiBold"/><Setter Property="Cursor" Value="Hand"/>
   <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="Surface" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="8" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="{TemplateBinding VerticalContentAlignment}"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Surface" Property="Background" Value="#1B3048"/><Setter TargetName="Surface" Property="BorderBrush" Value="#23D7F2"/></Trigger><Trigger Property="IsPressed" Value="True"><Setter TargetName="Surface" Property="Background" Value="#23405A"/></Trigger><Trigger Property="IsEnabled" Value="False"><Setter TargetName="Surface" Property="Opacity" Value="0.45"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
  </Style>
 </Application.Resources>
</Application>
'@
[IO.File]::WriteAllText((Join-Path $root 'App.xaml'),$app,[Text.UTF8Encoding]::new($false))

# Sidebar: fewer visual distractions, grouped destinations, consistent click targets.
$sidebar=@'
    private UIElement BuildSidebar()
    {
        var border=new Border{Background=BrushFrom("#0B1421"),BorderBrush=Line,BorderThickness=new Thickness(1),CornerRadius=new CornerRadius(12),Padding=new Thickness(10)};
        var dock=new DockPanel();
        var brand=new StackPanel{Orientation=Orientation.Horizontal,Margin=new Thickness(2,3,2,16),VerticalAlignment=VerticalAlignment.Center};
        brand.Children.Add(new Border{Width=34,Height=34,CornerRadius=new CornerRadius(9),Background=BrushFrom("#123145"),BorderBrush=Accent,BorderThickness=new Thickness(1),Child=new TextBlock{Text="EP",Foreground=Accent,FontWeight=FontWeights.Black,FontSize=13,HorizontalAlignment=HorizontalAlignment.Center,VerticalAlignment=VerticalAlignment.Center}});
        var brandText=new StackPanel{Margin=new Thickness(9,0,0,0),VerticalAlignment=VerticalAlignment.Center};
        brandText.Children.Add(new TextBlock{Text="CONTROL CENTER",Foreground=MainText,FontSize=11,FontWeight=FontWeights.Bold});
        brandText.Children.Add(new TextBlock{Text="GAMING SYSTEM TOOLS",Foreground=Muted,FontSize=8,Margin=new Thickness(0,2,0,0)});
        brand.Children.Add(brandText);DockPanel.SetDock(brand,Dock.Top);dock.Children.Add(brand);
        var footer=new TextBlock{Text="LOCAL MONITORING  •  WINDOWS X64",Foreground=Muted,FontSize=8,TextWrapping=TextWrapping.Wrap,Margin=new Thickness(3,12,3,2)};
        DockPanel.SetDock(footer,Dock.Bottom);dock.Children.Add(footer);
        var nav=new StackPanel();
        void Section(string title)
        {
            nav.Children.Add(new TextBlock{Text=title,Foreground=BrushFrom("#6F8CA5"),FontSize=9,FontWeight=FontWeights.Bold,Margin=new Thickness(8,12,0,4)});
        }
        void Item(string icon,string label,string route)
        {
            var content=new Grid();content.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(30)});content.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1,GridUnitType.Star)});
            var glyph=new TextBlock{Text=icon,FontSize=16,Foreground=Muted,VerticalAlignment=VerticalAlignment.Center,HorizontalAlignment=HorizontalAlignment.Center,FontFamily=new FontFamily("Segoe UI Symbol")};content.Children.Add(glyph);
            var text=new TextBlock{Text=label,FontSize=12,Foreground=Muted,FontWeight=FontWeights.SemiBold,VerticalAlignment=VerticalAlignment.Center,TextTrimming=TextTrimming.CharacterEllipsis};Grid.SetColumn(text,1);content.Children.Add(text);
            var b=new Button{Content=content,Tag=route,Height=40,HorizontalContentAlignment=HorizontalAlignment.Stretch,Padding=new Thickness(5,4,8,4),Margin=new Thickness(0,1,0,1),Background=Brushes.Transparent,Foreground=Muted,BorderBrush=Brushes.Transparent,BorderThickness=new Thickness(1),FontSize=12,Cursor=System.Windows.Input.Cursors.Hand};
            _navButtons[route]=b;b.Click+=(_,_)=>Navigate(route);
            b.MouseEnter+=(_,_)=>{if(_currentPage!=route){b.Background=BrushFrom("#142235");text.Foreground=MainText;glyph.Foreground=MainText;}};
            b.MouseLeave+=(_,_)=>{if(_currentPage!=route){b.Background=Brushes.Transparent;text.Foreground=Muted;glyph.Foreground=Muted;}};
            nav.Children.Add(b);
        }
        Section("INÍCIO");Item("⌂","Visão geral","Painel principal");
        Section("OTIMIZAÇÃO");Item("⟡","Automática","Otimização automática");Item("⌘","Manual","Otimização manual");Item("🎮","Modo gamer","Modo gamer");Item("◈","FiveM","FiveM");
        Section("MONITORAMENTO");Item("▣","CPU e memória","CPU e memória");Item("▤","GPU e gráficos","GPU e gráficos");Item("⇅","Rede","Internet e rede");Item("▱","Armazenamento","Armazenamento");
        Section("FERRAMENTAS");Item("◉","Diagnóstico","Diagnóstico do sistema");Item("⚒","Manutenção","Manutenção");Item("↥","Inicialização","Inicialização");Item("◷","Benchmark","Benchmark");Item("⟲","Backup e recuperação","Backup e recuperação");Item("⚙","Configurações e logs","Logs e informações");
        var scroll=new ScrollViewer{VerticalScrollBarVisibility=ScrollBarVisibility.Auto,HorizontalScrollBarVisibility=ScrollBarVisibility.Disabled,Content=nav};
        dock.Children.Add(scroll);border.Child=dock;return border;
    }

'@
ReplaceMethod $main '    private UIElement BuildSidebar()' '    private void Navigate(string page)' $sidebar

# Primary shell branding and remove footer actions that were only aliases to the log page.
ReplaceOnce $main 'Background = new LinearGradientBrush(BrushFrom("#FFB02E").Color, BrushFrom("#E76500").Color, 35),' 'Background = new LinearGradientBrush(BrushFrom("#15384C").Color, BrushFrom("#0D1C2B").Color, 35),'
ReplaceOnce $main 'BorderBrush = BrushFrom("#FFB34D"), BorderThickness = new Thickness(1),' 'BorderBrush = Accent, BorderThickness = new Thickness(1),'
ReplaceOnce $main 'Text = "SYSTEM TELEMETRY ONLINE"' 'Text = "MONITORAMENTO LOCAL ATIVO"'
$from='        var links = new StackPanel { Orientation = Orientation.Horizontal, VerticalAlignment = VerticalAlignment.Center };'
$to='        Grid.SetRow(footer, 2); shell.Children.Add(footer);'
$txt=[IO.File]::ReadAllText($main);$a=$txt.IndexOf($from);$b=$txt.IndexOf($to,$a)
if($a -lt 0 -or $b -lt 0){throw 'Footer range not found'}
$footer='        var localInfo = new TextBlock { Text = "DADOS LOCAIS  •  SEM ENVIO DE TELEMETRIA", Foreground = Muted, FontSize = 9, VerticalAlignment = VerticalAlignment.Center };' + $nl + '        Grid.SetColumn(localInfo, 1); footer.Children.Add(localInfo);' + $nl
$txt=$txt.Substring(0,$a)+$footer+$txt.Substring($b);[IO.File]::WriteAllText($main,$txt,[Text.UTF8Encoding]::new($false))

# Cleaner, larger dashboard. No synthetic overall score, no disabled fake power profiles.
$dashboard=@'
    private void ShowDashboard()
    {
        if(_content==null)return;
        _content.Children.Clear();
        var stack=new StackPanel{Margin=new Thickness(10,8,12,12)};
        var heading=new StackPanel{Margin=new Thickness(4,2,4,16)};
        heading.Children.Add(new TextBlock{Text="Visão geral",Foreground=MainText,FontSize=28,FontWeight=FontWeights.Bold});
        heading.Children.Add(new TextBlock{Text="Estado atual do computador e ferramentas de desempenho.",Foreground=Muted,FontSize=13,Margin=new Thickness(0,4,0,0)});
        stack.Children.Add(heading);

        var metrics=new UniformGrid{Columns=3,Margin=new Thickness(0,0,0,12)};
        var cpu=MetricPanel("PROCESSADOR","CPU",Accent,"Aguardando","Uso total do processador",out _cpuValue,out _cpuInfo,out _cpuBar);
        var gpu=MetricPanel("PLACA DE VÍDEO","GPU",BrushFrom("#9B83F6"),"N/D","Carga informada pelo driver/sensor",out _gpuValue,out _gpuInfo,out _gpuBar);
        var ram=MetricPanel("MEMÓRIA","RAM",BrushFrom("#55D6A7"),"Aguardando","Memória física em uso",out _ramValue,out _ramInfo,out _ramBar);
        metrics.Children.Add(cpu);metrics.Children.Add(gpu);metrics.Children.Add(ram);stack.Children.Add(metrics);

        var detailGrid=new Grid{Margin=new Thickness(0,0,0,12)};
        detailGrid.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1.15,GridUnitType.Star)});
        detailGrid.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1.0,GridUnitType.Star)});
        detailGrid.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1.0,GridUnitType.Star)});

        var storage=DashboardPanel("ARMAZENAMENTO","Uso das unidades prontas. O tipo físico (SSD/HDD) não é presumido.");
        var readyDrives=DriveInfo.GetDrives().Where(d=>{try{return d.IsReady;}catch{return false;}}).OrderBy(d=>d.Name).Take(5).ToList();
        foreach(var drive in readyDrives)
        {
            var row=StorageDriveRow(drive,out var usageBar);Add(storage,row);
            if(string.Equals(drive.Name,System.IO.Path.GetPathRoot(Environment.SystemDirectory),StringComparison.OrdinalIgnoreCase))_systemDiskBar=usageBar;
        }
        if(readyDrives.Count==0)Add(storage,Label("Nenhuma unidade disponível.",12));
        Grid.SetColumn(storage,0);detailGrid.Children.Add(storage);

        var temps=DashboardPanel("TEMPERATURAS","Somente leituras válidas fornecidas pelos sensores.");
        Add(temps,TemperatureRow("CPU",out _cpuTempValue,out _cpuTemperatureBar,Accent));
        Add(temps,TemperatureRow("GPU",out _gpuTempValue,out _gpuTemperatureBar,BrushFrom("#9B83F6")));
        _cpuClockInfo=Label("Clock CPU: N/D",11);_gpuClockInfo=Label("Clock GPU: N/D",11);
        Add(temps,_cpuClockInfo);Add(temps,_gpuClockInfo);
        Add(temps,Label("Sem sensor compatível: N/D. O app não substitui valores ausentes por zero.",10));
        Grid.SetColumn(temps,1);detailGrid.Children.Add(temps);

        var network=DashboardPanel("REDE","Taxa agregada dos adaptadores ativos.");
        Add(network,NetworkTrafficRow("↓","Download",out var downloadValue,Accent));
        Add(network,NetworkTrafficRow("↑","Upload",out var uploadValue,BrushFrom("#55D6A7")));
        _networkDetails=Label("IPv4: detectando • Gateway: detectando",10);
        _networkDetails.Tag=(downloadValue,uploadValue);Add(network,_networkDetails);
        Grid.SetColumn(network,2);detailGrid.Children.Add(network);
        stack.Children.Add(detailGrid);

        var actionGrid=new UniformGrid{Columns=3,Margin=new Thickness(0,0,0,12)};
        var auto=DashboardPanel("OTIMIZAÇÃO AUTOMÁTICA","Fluxo guiado. Você escolhe quais ações autorizar.");
        Add(auto,Label("Analisa e aplica apenas as opções selecionadas, com confirmação antes das mudanças.",12));
        Add(auto,Action("Abrir otimização automática",()=>Navigate("Otimização automática"),true));
        actionGrid.Children.Add(auto);

        var manual=DashboardPanel("AJUSTES MANUAIS","Controle individual das ferramentas disponíveis.");
        Add(manual,Label("Planos de energia, opções nativas de jogos, inicialização e manutenção.",12));
        Add(manual,Action("Abrir ajustes manuais",()=>Navigate("Otimização manual")));
        actionGrid.Children.Add(manual);

        var bench=DashboardPanel("BENCHMARK","Testes locais de CPU e armazenamento.");
        Add(bench,Label("Medições sintéticas para comparar a mesma máquina. Não representam FPS de jogos.",12));
        Add(bench,Action("Abrir benchmark",()=>Navigate("Benchmark")));
        actionGrid.Children.Add(bench);
        stack.Children.Add(actionGrid);

        var hardware=DashboardPanel("INFORMAÇÕES DO COMPUTADOR","Identificação fornecida pelo Windows e pelos drivers disponíveis.");
        var info=new Grid();
        info.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1,GridUnitType.Star)});
        info.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1,GridUnitType.Star)});
        var left=new StackPanel{Margin=new Thickness(0,0,14,0)};
        left.Children.Add(InfoLine("Processador",out _systemCpu));
        left.Children.Add(InfoLine("Memória RAM",out _systemRam));
        left.Children.Add(InfoLine("Placa de vídeo",out _systemGpu));
        var right=new StackPanel{Margin=new Thickness(14,0,0,0)};
        right.Children.Add(InfoLine("Windows",out _systemOs));
        right.Children.Add(InfoLine("Driver de vídeo",out _systemDriver));
        right.Children.Add(InfoLine("Unidade do sistema",out _systemDriveInfo));
        Grid.SetColumn(left,0);info.Children.Add(left);Grid.SetColumn(right,1);info.Children.Add(right);
        Add(hardware,info);stack.Children.Add(hardware);

        var scroll=new ScrollViewer{VerticalScrollBarVisibility=ScrollBarVisibility.Auto,HorizontalScrollBarVisibility=Disabled,Content=stack,Padding=new Thickness(0,0,5,0)};
        _content.Children.Add(scroll);
        RefreshDashboardSystemInfo();RefreshLiveMetrics();ApplyHardwareTelemetryToDashboard();
    }

    private Border MetricPanel(string title,string shortName,Brush accent,string initial,string detail,
        out TextBlock valueRef,out TextBlock infoRef,out ProgressBar barRef)
    {
        var body=new StackPanel();
        var top=new Grid();top.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1,GridUnitType.Star)});top.ColumnDefinitions.Add(new ColumnDefinition{Width=GridLength.Auto});
        var name=new TextBlock{Text=title,Foreground=Muted,FontSize=11,FontWeight=FontWeights.Bold,VerticalAlignment=VerticalAlignment.Center};
        top.Children.Add(name);
        var badge=new Border{Background=BrushFrom("#1A2A3B"),CornerRadius=new CornerRadius(6),Padding=new Thickness(8,3,8,3),Child=new TextBlock{Text=shortName,Foreground=accent,FontSize=10,FontWeight=FontWeights.Bold}};
        Grid.SetColumn(badge,1);top.Children.Add(badge);body.Children.Add(top);
        valueRef=new TextBlock{Text=initial,Foreground=MainText,FontSize=30,FontWeight=FontWeights.Bold,Margin=new Thickness(0,12,0,3)};
        body.Children.Add(valueRef);
        barRef=new ProgressBar{Minimum=0,Maximum=100,Value=0,Height=7,Background=BrushFrom("#1C2A3A"),Foreground=accent,BorderThickness=new Thickness(0),Margin=new Thickness(0,4,0,8)};
        body.Children.Add(barRef);
        infoRef=new TextBlock{Text=detail,Foreground=Muted,FontSize=11,TextWrapping=TextWrapping.Wrap,MinHeight=30};
        body.Children.Add(infoRef);
        return new Border{Background=PanelBrush,BorderBrush=Line,BorderThickness=new Thickness(1),CornerRadius=new CornerRadius(12),Padding=new Thickness(18),Margin=new Thickness(4),MinHeight=145,Child=body};
    }

'@
ReplaceMethod $main '    private void ShowDashboard()' '    private UIElement SensorUnavailableRow' $dashboard

# Dashboard cards and secondary-page cards share one restrained visual language.
$cardMethod=@'
    private Border DashboardPanel(string title,string? subtitle=null)
    {
        var body=new StackPanel();
        body.Children.Add(new TextBlock{Text=title,Foreground=MainText,FontSize=14,FontWeight=FontWeights.Bold});
        if(!string.IsNullOrWhiteSpace(subtitle))body.Children.Add(new TextBlock{Text=subtitle,Foreground=Muted,FontSize=11,TextWrapping=TextWrapping.Wrap,Margin=new Thickness(0,4,0,12)});
        return new Border{Background=BrushFrom("#101927"),BorderBrush=BrushFrom("#23384E"),BorderThickness=new Thickness(1),CornerRadius=new CornerRadius(12),Padding=new Thickness(16),Margin=new Thickness(4),Child=body,Tag=body};
    }

'@
ReplaceMethod $main '    private Border DashboardPanel(' '    private (Grid Gauge, ShapePath Arc, TextBlock Center) CreateRingGauge' $cardMethod

# Increase legibility on detailed pages and fix primary button contrast.
ReplaceOnce $main 'FontSize = 15, FontWeight = FontWeights.Bold' 'FontSize = 17, FontWeight = FontWeights.Bold'
ReplaceOnce $main 'Foreground = Muted, FontSize = 11, TextWrapping = TextWrapping.Wrap, Margin = new Thickness(0, 5, 0, 10)' 'Foreground = Muted, FontSize = 12, TextWrapping = TextWrapping.Wrap, Margin = new Thickness(0, 6, 0, 12)'
ReplaceOnce $main 'Background = primary ? Accent : PanelAlt, Foreground = MainText, BorderBrush = primary ? Accent : Line' 'Background = primary ? Accent : PanelAlt, Foreground = primary ? BrushFrom("#07121D") : MainText, BorderBrush = primary ? Accent : Line'
# Bigger storage and hardware information labels.
ReplaceOnce $main 'FontSize = 8, Margin = new Thickness(0, 2, 0, 3)' 'FontSize = 10, Margin = new Thickness(0, 3, 0, 5)'
ReplaceOnce $main 'Foreground = Muted, FontSize = 9, VerticalAlignment = VerticalAlignment.Top' 'Foreground = Muted, FontSize = 11, VerticalAlignment = VerticalAlignment.Top'
ReplaceOnce $main 'Foreground = MainText, FontSize = 9, FontWeight = FontWeights.SemiBold, TextTrimming' 'Foreground = MainText, FontSize = 11, FontWeight = FontWeights.SemiBold, TextTrimming'

# Add GPU usage bar; update metric bars from actual telemetry.
ReplaceOnce $main 'private ProgressBar? _cpuBar, _ramBar;' 'private ProgressBar? _cpuBar, _gpuBar, _ramBar;'
ReplaceOnce $main 'if (_cpuValue != null) _cpuValue.Text = $"{snapshot.CpuPercent:0}%";' 'if (_cpuValue != null) _cpuValue.Text = $"{snapshot.CpuPercent:0}%";' + $nl + '            if (_cpuBar != null) _cpuBar.Value = Math.Clamp(snapshot.CpuPercent, 0, 100);'
ReplaceOnce $main 'if (_ramValue != null) _ramValue.Text = $"{snapshot.MemoryPercent:0}%";' 'if (_ramValue != null) _ramValue.Text = $"{snapshot.MemoryPercent:0}%";' + $nl + '            if (_ramBar != null) _ramBar.Value = Math.Clamp(snapshot.MemoryPercent, 0, 100);'
ReplaceOnce $main 'if (_diskValue != null) _diskValue.Text = $"{usedDiskPercent:0}%";' 'if (_diskValue != null) _diskValue.Text = $"{usedDiskPercent:0}%";'
ReplaceOnce $main 'if (_systemDiskBar != null) _systemDiskBar.Value = usedDiskPercent;' 'if (_systemDiskBar != null) _systemDiskBar.Value = usedDiskPercent;'
ReplaceOnce $main '            UpdateDashboardHealth();' ''
ReplaceOnce $main '        RefreshDashboardSystemInfo(); UpdateDashboardHealth();' '        RefreshDashboardSystemInfo();'
ReplaceOnce $main '        if (_gpuValue != null) _gpuValue.Text = h.GpuLoadPercent.HasValue ? $"{h.GpuLoadPercent.Value:0}%" : "N/D";' '        if (_gpuValue != null) _gpuValue.Text = h.GpuLoadPercent.HasValue ? $"{h.GpuLoadPercent.Value:0}%" : "N/D";' + $nl + '        if (_gpuBar != null) _gpuBar.Value = h.GpuLoadPercent.HasValue ? Math.Clamp(h.GpuLoadPercent.Value, 0, 100) : 0;'
ReplaceOnce $main '        if (h.GpuLoadPercent.HasValue) SetRing(_gpuRingPath, h.GpuLoadPercent.Value, 58, 6);' ''
ReplaceOnce $main '        RefreshDashboardSystemInfo();' '        RefreshDashboardSystemInfo();'

# Correct terminology; the Windows system volume is not necessarily an SSD.
ReplaceOnce $main 'DashboardMetric("SSD", "▱"' 'DashboardMetric("ARMAZENAMENTO", "▱"'
ReplaceOnce $main 'Uso da unidade do Windows' 'Uso da unidade do Windows'
# Remove misleading overall-score updates if a stale call remained.
ReplaceOnce $main '        SetRing(_performanceRingPath, score, 126, 9);' ''
# Do not treat zero/invalid sensor temperatures as real component readings.
$hw=Join-Path $root 'Services/HardwareSensorService.cs'
ReplaceOnce $hw '.Where(s => s.Value.HasValue && s.SensorType.ToString().Equals(sensorType, StringComparison.OrdinalIgnoreCase))' '.Where(s => s.Value.HasValue && s.SensorType.ToString().Equals(sensorType, StringComparison.OrdinalIgnoreCase))' + $nl + '            .Where(s => !sensorType.Equals("Temperature", StringComparison.OrdinalIgnoreCase) || (s.Value!.Value > 1 && s.Value.Value < 120))'
# Keep network/temperature bars visually quiet until a real value exists.
ReplaceOnce $main 'value = new TextBlock { Text = "N/D", Foreground = Muted, FontSize = 9' 'value = new TextBlock { Text = "N/D", Foreground = Muted, FontSize = 11'
ReplaceOnce $main 'bar = new ProgressBar { Minimum = 0, Maximum = 100, Height = 7' 'bar = new ProgressBar { Minimum = 0, Maximum = 100, Value = 0, Height = 7'

# Update app shell dimensions and version/about labels.
$window=Join-Path $root 'MainWindow.xaml';$x=[IO.File]::ReadAllText($window)
$x=$x.Replace('Title="EXTREME PERFORMANCE" Height="940" Width="1640" MinHeight="760" MinWidth="1240"','Title="EXTREME PERFORMANCE | CYBER GAMING OPTIMIZER" Height="900" Width="1460" MinHeight="760" MinWidth="1180"')
[IO.File]::WriteAllText($window,$x,[Text.UTF8Encoding]::new($false))
ReplaceOnce $main 'Build 1.0 • Windows x64 • .NET 10 WPF' 'Build 1.3.1 • Windows x64 • .NET 10 WPF'
ReplaceOnce $main 'var up = TimeSpan.FromMilliseconds(Environment.TickCount64);' 'var up = TimeSpan.FromMilliseconds(Environment.TickCount64);'

$p=Join-Path $root 'ExtremePerformance.csproj';$pt=[IO.File]::ReadAllText($p).Replace('<Version>1.3.0</Version>','<Version>1.3.1</Version>').Replace('<FileVersion>1.3.0.0</FileVersion>','<FileVersion>1.3.1.0</FileVersion>');[IO.File]::WriteAllText($p,$pt,[Text.UTF8Encoding]::new($false))
$readme=@'
# EXTREME PERFORMANCE 1.3.1 — CYBER GAMING EDITION

Desktop WPF utility for Windows x64. The interface focuses on verified local readings and on clearly separated automatic/manual tools.

## Live information
CPU load, RAM use, GPU load and temperatures are displayed only when supplied by Windows, the GPU driver or a supported sensor. Missing sensor values appear as N/D. Network rates are aggregate traffic on active adapters. Storage data reports actual drive space; it does not assume that the Windows volume is an SSD.

## Tools
- Automatic profile: optional restore-point request, save-and-switch power plan, and optional user TEMP cleanup.
- Manual controls: energy plans with original-plan backup/restore, Windows graphics/Game Mode settings, DNS cache flush, startup registry entries with backup/restore, and selected-process High priority with restoration.
- System diagnostics: SFC verify-only, DISM ScanHealth and CHKDSK online scan.
- Network diagnostics and FiveM process/location helpers.
- Synthetic CPU and 64 MB sequential disk benchmarks. They do not measure in-game FPS or frametime.

## Safety and interpretation
No synthetic overall-performance score is shown. The software does not promise FPS or ping gains, disable Defender/Firewall/UAC/Windows Update/anti-cheat, terminate processes automatically, or apply BIOS/voltage/overclock settings. TEMP cleanup is optional and not reversible. Power plan changes and supported startup changes have recovery records.

The GitHub Actions workflow publishes a Windows x64 single-file executable and a source archive.
'@
[IO.File]::WriteAllText((Join-Path $root 'README.md'),$readme,[Text.UTF8Encoding]::new($false))
Write-Host 'UI_REDESIGN_PATCH_OK'
