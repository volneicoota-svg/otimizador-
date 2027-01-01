$ErrorActionPreference='Stop'
$nl=[Environment]::NewLine
function ReplaceOnce([string]$Path,[string]$Old,[string]$New) {
  $s=[IO.File]::ReadAllText($Path); $cr=[char]13; $lf=[char]10; $pair=$cr.ToString()+$lf.ToString()
  $s=$s.Replace($pair,$lf.ToString()); $Old=$Old.Replace($pair,$lf.ToString()); $New=$New.Replace($pair,$lf.ToString())
  if(-not $s.Contains($Old)){ $preview=$Old.Substring(0,[Math]::Min(100,$Old.Length)); throw "Anchor missing in $Path :: $preview" }
  [IO.File]::WriteAllText($Path,$s.Replace($Old,$New),[Text.UTF8Encoding]::new($false))
}
function ReplaceMethod([string]$Path,[string]$Start,[string]$Next,[string]$Replacement) {
  $s=[IO.File]::ReadAllText($Path); $cr=[char]13; $lf=[char]10; $pair=$cr.ToString()+$lf.ToString()
  $s=$s.Replace($pair,$lf.ToString()); $a=$s.IndexOf($Start)
  if($a -lt 0){throw "Method start missing: $Start"}
  $b=$s.IndexOf($Next,$a+$Start.Length)
  if($b -lt 0){throw "Next member missing: $Next"}
  $s=$s.Substring(0,$a)+$Replacement+$s.Substring($b)
  [IO.File]::WriteAllText($Path,$s,[Text.UTF8Encoding]::new($false))
}
$root='src';$main=Join-Path $root 'MainWindow.xaml.cs'
# Full-bleed frameless WPF window: no Windows white title bar or light border.
$xaml=@'
<Window x:Class="ExtremePerformance.MainWindow"
 xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
 xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
 Title="EXTREME PERFORMANCE"
 Width="1600" Height="940" MinWidth="1220" MinHeight="760"
 WindowStartupLocation="CenterScreen"
 WindowStyle="None" ResizeMode="CanResize" WindowState="Maximized"
 Background="#030711" AllowsTransparency="False"
 FontFamily="Segoe UI" Foreground="#F4F8FF">
 <Grid x:Name="Root" Background="#030711" ClipToBounds="True"/>
</Window>
'@
[IO.File]::WriteAllText((Join-Path $root 'MainWindow.xaml'),$xaml,[Text.UTF8Encoding]::new($false))

# Consistent dark cyber theme for every page, including all secondary tools.
$app=@'
<Application x:Class="ExtremePerformance.App" xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" StartupUri="MainWindow.xaml">
 <Application.Resources>
  <Color x:Key="AccentColor">#00D8FF</Color>
  <SolidColorBrush x:Key="Accent" Color="#00D8FF"/>
  <SolidColorBrush x:Key="Background" Color="#030711"/>
  <SolidColorBrush x:Key="Panel" Color="#071326"/>
  <SolidColorBrush x:Key="PanelAlt" Color="#0B1B32"/>
  <SolidColorBrush x:Key="Line" Color="#174A78"/>
  <SolidColorBrush x:Key="MainText" Color="#F4F8FF"/>
  <SolidColorBrush x:Key="MutedText" Color="#9AB4D0"/>
  <SolidColorBrush x:Key="Green" Color="#13E86B"/>
  <SolidColorBrush x:Key="Yellow" Color="#FFD166"/>
  <SolidColorBrush x:Key="Red" Color="#FF557F"/>
  <Style TargetType="Button">
   <Setter Property="Foreground" Value="#F4F8FF"/>
   <Setter Property="Background" Value="#0B1B32"/>
   <Setter Property="BorderBrush" Value="#145A91"/>
   <Setter Property="BorderThickness" Value="1"/>
   <Setter Property="Padding" Value="12,8"/>
   <Setter Property="FontFamily" Value="Segoe UI"/>
   <Setter Property="FontWeight" Value="SemiBold"/>
   <Setter Property="Cursor" Value="Hand"/>
   <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
   <Setter Property="Template">
    <Setter.Value>
     <ControlTemplate TargetType="Button">
      <Border x:Name="Surface" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="8" Padding="{TemplateBinding Padding}">
       <ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="{TemplateBinding VerticalContentAlignment}" RecognizesAccessKey="True"/>
      </Border>
      <ControlTemplate.Triggers>
       <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Surface" Property="Background" Value="#12345A"/><Setter TargetName="Surface" Property="BorderBrush" Value="#00D8FF"/></Trigger>
       <Trigger Property="IsPressed" Value="True"><Setter TargetName="Surface" Property="Background" Value="#075B94"/></Trigger>
       <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Surface" Property="Opacity" Value="0.42"/></Trigger>
      </ControlTemplate.Triggers>
     </ControlTemplate>
    </Setter.Value>
   </Setter>
  </Style>
  <Style TargetType="RadioButton">
   <Setter Property="Foreground" Value="#F4F8FF"/>
   <Setter Property="FontFamily" Value="Segoe UI"/>
   <Setter Property="FontSize" Value="12"/>
   <Setter Property="Margin" Value="2,4"/>
   <Setter Property="Cursor" Value="Hand"/>
  </Style>
  <Style TargetType="CheckBox">
   <Setter Property="Foreground" Value="#F4F8FF"/>
   <Setter Property="FontFamily" Value="Segoe UI"/>
   <Setter Property="FontSize" Value="12"/>
   <Setter Property="Margin" Value="2,4"/>
  </Style>
 </Application.Resources>
</Application>
'@
[IO.File]::WriteAllText((Join-Path $root 'App.xaml'),$app,[Text.UTF8Encoding]::new($false))

# Add the WPF effects namespace and profile state.
$s=[IO.File]::ReadAllText($main)
if(-not $s.Contains('using System.Windows.Media.Effects;')){$s=$s.Replace('using System.Windows.Media;','using System.Windows.Media;' + $nl + 'using System.Windows.Media.Effects;')}
[IO.File]::WriteAllText($main,$s,[Text.UTF8Encoding]::new($false))
ReplaceOnce $main '    private CheckBox? _autoPowerPlan, _autoRestorePoint, _autoCleanTemp;' ('    private CheckBox? _autoPowerPlan, _autoRestorePoint, _autoCleanTemp;' + $nl + '    private RadioButton? _profileEco, _profileGamerOption;' + $nl + '    private bool _syncingPowerModes;' + $nl + '    private TextBlock? _dashboardStatus;')

$buildShell=@'
    private void BuildShell()
    {
        Root.Children.Clear();
        Root.Background=AppBackground;
        var shell=new Grid{Background=AppBackground,ClipToBounds=true};
        shell.RowDefinitions.Add(new RowDefinition{Height=new GridLength(86)});
        shell.RowDefinitions.Add(new RowDefinition{Height=new GridLength(1,GridUnitType.Star)});
        shell.RowDefinitions.Add(new RowDefinition{Height=new GridLength(34)});

        var header=new Border
        {
            Background=new LinearGradientBrush(BrushFrom("#050B18").Color,BrushFrom("#06152B").Color,0),
            BorderBrush=BrushFrom("#164D82"),BorderThickness=new Thickness(0,0,0,1),
            Padding=new Thickness(22,8,18,8)
        };
        var headerGrid=new Grid();
        headerGrid.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(82)});
        headerGrid.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1,GridUnitType.Star)});
        headerGrid.ColumnDefinitions.Add(new ColumnDefinition{Width=GridLength.Auto});
        var logo=new TextBlock{Text="EP",FontSize=35,FontWeight=FontWeights.Black,FontStyle=FontStyles.Italic,Foreground=Accent,VerticalAlignment=VerticalAlignment.Center,HorizontalAlignment=HorizontalAlignment.Center};
        var logoWrap=new Border{BorderBrush=Accent,BorderThickness=new Thickness(0,0,2,0),Padding=new Thickness(0,0,16,0),Child=logo};
        headerGrid.Children.Add(logoWrap);

        var brand=new StackPanel{VerticalAlignment=VerticalAlignment.Center,Margin=new Thickness(18,0,0,0)};
        brand.Children.Add(new TextBlock{Text="EXTREME PERFORMANCE",FontSize=24,FontWeight=FontWeights.Black,FontStyle=FontStyles.Italic,Foreground=MainText});
        brand.Children.Add(new TextBlock{Text="OTIMIZAÇÃO  •  DESEMPENHO  •  ESTABILIDADE",FontSize=10,FontWeight=FontWeights.Bold,Foreground=BrushFrom("#94BDE7"),Margin=new Thickness(2,2,0,0)});
        Grid.SetColumn(brand,1);headerGrid.Children.Add(brand);

        var right=new StackPanel{Orientation=Orientation.Horizontal,VerticalAlignment=VerticalAlignment.Center};
        var version=new TextBlock{Text="♛  Versão 1.4.0",Foreground=BrushFrom("#F7C948"),FontSize=12,FontWeight=FontWeights.SemiBold,VerticalAlignment=VerticalAlignment.Center,Margin=new Thickness(0,0,18,0)};
        right.Children.Add(version);
        var online=new StackPanel{Orientation=Orientation.Horizontal,VerticalAlignment=VerticalAlignment.Center,Margin=new Thickness(0,0,20,0)};
        online.Children.Add(new Ellipse{Width=10,Height=10,Fill=Green,Margin=new Thickness(0,0,8,0)});
        online.Children.Add(new TextBlock{Text="SISTEMA MONITORADO",Foreground=BrushFrom("#D5E8FA"),FontSize=11,VerticalAlignment=VerticalAlignment.Center});
        right.Children.Add(online);
        Button WindowButton(string caption,string tip,Action action,bool close=false)
        {
            var button=new Button{Content=caption,Tag="window-control",ToolTip=tip,Width=38,Height=32,Margin=new Thickness(2,0,2,0),Padding=new Thickness(0),Background=Brushes.Transparent,BorderBrush=Brushes.Transparent,Foreground=close?BrushFrom("#FF8297"):MainText,FontSize=close?19:16,FontWeight=FontWeights.Normal};
            button.Click+=(_,_)=>action();return button;
        }
        right.Children.Add(WindowButton("—","Minimizar",()=>WindowState=WindowState.Minimized));
        right.Children.Add(WindowButton("□","Restaurar / Maximizar",()=>WindowState=WindowState==WindowState.Maximized?WindowState.Normal:WindowState.Maximized));
        right.Children.Add(WindowButton("×","Fechar",Close,true));
        var settings=new Button{Content="⚙",Width=35,Height=35,Margin=new Thickness(12,0,0,0),Padding=new Thickness(0),Background=BrushFrom("#0B1B32"),BorderBrush=BrushFrom("#165A91"),Foreground=Accent,FontSize=18,ToolTip="Configurações"};
        settings.Click+=(_,_)=>Navigate("Logs e informações");right.Children.Add(settings);
        Grid.SetColumn(right,2);headerGrid.Children.Add(right);
        header.Child=headerGrid;
        header.MouseLeftButtonDown+=(_,e)=>
        {
            if(e.ChangedButton==System.Windows.Input.MouseButton.Left && e.OriginalSource is not Button)
            {
                if(e.ClickCount==2)WindowState=WindowState==WindowState.Maximized?WindowState.Normal:WindowState.Maximized;
                else {try{DragMove();}catch{}}
            }
        };
        Grid.SetRow(header,0);shell.Children.Add(header);

        var body=new Grid{Margin=new Thickness(10,10,10,7)};
        body.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(238)});
        body.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1,GridUnitType.Star)});
        var sidebar=BuildSidebar();Grid.SetColumn(sidebar,0);body.Children.Add(sidebar);
        var contentBorder=new Border{Background=AppBackground,Margin=new Thickness(10,0,0,0),CornerRadius=new CornerRadius(12),ClipToBounds=true};
        _content=new Grid();contentBorder.Child=_content;Grid.SetColumn(contentBorder,1);body.Children.Add(contentBorder);
        Grid.SetRow(body,1);shell.Children.Add(body);

        var footer=new Grid{Margin=new Thickness(18,0,18,5)};
        footer.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1,GridUnitType.Star)});
        footer.ColumnDefinitions.Add(new ColumnDefinition{Width=GridLength.Auto});
        var footerLeft=new StackPanel{Orientation=Orientation.Horizontal,VerticalAlignment=VerticalAlignment.Center};
        footerLeft.Children.Add(new Ellipse{Width=9,Height=9,Fill=Green,Margin=new Thickness(0,0,8,0)});
        _status=new TextBlock{Text="Sistema monitorado • leituras locais em tempo real",Foreground=BrushFrom("#D4E5F7"),FontSize=10,VerticalAlignment=VerticalAlignment.Center};
        footerLeft.Children.Add(_status);footer.Children.Add(footerLeft);
        var footerRight=new TextBlock{Text="EXTREME PERFORMANCE   •   POTENCIAL MÁXIMO DO SEU PC",Foreground=BrushFrom("#86BCEB"),FontSize=9,VerticalAlignment=VerticalAlignment.Center};
        Grid.SetColumn(footerRight,1);footer.Children.Add(footerRight);
        Grid.SetRow(footer,2);shell.Children.Add(footer);

        Root.Children.Add(shell);
        ShowDashboard();UpdateSidebarSelection();
    }

'@
ReplaceMethod $main '    private void BuildShell()' '    private Grid? _content;' $buildShell

$sidebar=@'
    private UIElement BuildSidebar()
    {
        var outer=new Border{Background=new LinearGradientBrush(BrushFrom("#061326").Color,BrushFrom("#040B17").Color,90),BorderBrush=BrushFrom("#124675"),BorderThickness=new Thickness(1),CornerRadius=new CornerRadius(14),Padding=new Thickness(10)};
        var layout=new Grid();
        layout.RowDefinitions.Add(new RowDefinition{Height=new GridLength(1,GridUnitType.Star)});
        layout.RowDefinitions.Add(new RowDefinition{Height=new GridLength(160)});
        var nav=new StackPanel{Margin=new Thickness(0,1,0,8)};
        void Item(string icon,string label,string route)
        {
            var content=new Grid();
            content.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(42)});
            content.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1,GridUnitType.Star)});
            var glyph=new TextBlock{Text=icon,Foreground=BrushFrom("#A8C8E6"),FontSize=21,FontWeight=FontWeights.SemiBold,VerticalAlignment=VerticalAlignment.Center,HorizontalAlignment=HorizontalAlignment.Center,FontFamily=new FontFamily("Segoe UI Symbol")};
            content.Children.Add(glyph);
            var text=new TextBlock{Text=label,Foreground=MainText,FontSize=12,FontWeight=FontWeights.SemiBold,VerticalAlignment=VerticalAlignment.Center,TextWrapping=TextWrapping.Wrap};
            Grid.SetColumn(text,1);content.Children.Add(text);
            var button=new Button{Content=content,Tag=route,Height=49,HorizontalContentAlignment=HorizontalAlignment.Stretch,Padding=new Thickness(5,4,7,4),Margin=new Thickness(0,2,0,2),Background=Brushes.Transparent,BorderBrush=Brushes.Transparent,BorderThickness=new Thickness(1),Cursor=System.Windows.Input.Cursors.Hand};
            _navButtons[route]=button;button.Click+=(_,_)=>Navigate(route);
            button.MouseEnter+=(_,_)=>{if(_currentPage!=route){button.Background=BrushFrom("#102C4A");button.BorderBrush=BrushFrom("#155A91");}};
            button.MouseLeave+=(_,_)=>{if(_currentPage!=route){button.Background=Brushes.Transparent;button.BorderBrush=Brushes.Transparent;}};
            nav.Children.Add(button);
        }
        Item("⌂","Painel Principal","Painel principal");
        Item("ϟ","Otimização Automática","Otimização automática");
        Item("☷","Modo Manual","Otimização manual");
        Item("▥","Monitoramento","CPU e memória");
        Item("◉","Benchmark","Benchmark");
        Item("♧","Limpeza de Sistema","Manutenção");
        Item("⇧","Gerenciador de Inicialização","Inicialização");
        Item("🎮","Perfis de Jogos","Modo gamer");
        Item("⚙","Configurações","Logs e informações");
        Item("ⓘ","Sobre o Programa","Sobre o Programa");
        var scroll=new ScrollViewer{VerticalScrollBarVisibility=ScrollBarVisibility.Auto,HorizontalScrollBarVisibility=ScrollBarVisibility.Disabled,Content=nav};
        Grid.SetRow(scroll,0);layout.Children.Add(scroll);

        var promoBody=new StackPanel{VerticalAlignment=VerticalAlignment.Center,HorizontalAlignment=HorizontalAlignment.Center};
        promoBody.Children.Add(new TextBlock{Text="🎮",FontSize=42,Foreground=Accent,HorizontalAlignment=HorizontalAlignment.Center,Margin=new Thickness(0,0,0,5)});
        promoBody.Children.Add(new TextBlock{Text="JOGUE SEM LIMITES",Foreground=MainText,FontSize=13,FontWeight=FontWeights.Black,HorizontalAlignment=HorizontalAlignment.Center});
        promoBody.Children.Add(new TextBlock{Text="Desempenho máximo\\nem cada partida!",Foreground=BrushFrom("#C5D9EE"),FontSize=11,TextAlignment=TextAlignment.Center,Margin=new Thickness(0,7,0,0)});
        var promo=new Border{Background=new LinearGradientBrush(BrushFrom("#061A3A").Color,BrushFrom("#160C35").Color,35),BorderBrush=new LinearGradientBrush(BrushFrom("#00D8FF").Color,BrushFrom("#8C31FF").Color,0),BorderThickness=new Thickness(1),CornerRadius=new CornerRadius(13),Padding=new Thickness(8),Margin=new Thickness(0,6,0,0),Child=promoBody,Effect=new DropShadowEffect{Color=Color.FromRgb(0,110,255),BlurRadius=16,ShadowDepth=0,Opacity=.2}};
        Grid.SetRow(promo,1);layout.Children.Add(promo);
        outer.Child=layout;return outer;
    }

'@
ReplaceMethod $main '    private UIElement BuildSidebar()' '    private void Navigate(string page)' $sidebar

# Add route aliases and about page entry.
ReplaceOnce $main '            case "Otimização manual": ShowManualOptimization(); break;' ('            case "Otimização manual": ShowManualOptimization(); break;' + $nl +
'            case "Sobre o Programa": ShowAbout(); break;')

# Main dashboard: exact concept layout, all display values sourced from actual Windows/driver reads.
$dashboard=@'
    private void ShowDashboard()
    {
        if(_content==null)return;
        _content.Children.Clear();
        var page=new Grid{Margin=new Thickness(1),ClipToBounds=true};
        page.RowDefinitions.Add(new RowDefinition{Height=new GridLength(0.94,GridUnitType.Star)});
        page.RowDefinitions.Add(new RowDefinition{Height=new GridLength(1.7,GridUnitType.Star)});
        page.RowDefinitions.Add(new RowDefinition{Height=new GridLength(1.12,GridUnitType.Star)});
        page.RowSpacing=9;

        var top=new Grid{Margin=new Thickness(1)};
        top.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(3.35,GridUnitType.Star)});
        top.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1.05,GridUnitType.Star)});
        var hero=CreateHeroBanner();Grid.SetColumn(hero,0);top.Children.Add(hero);
        var status=CreateSystemStatusPanel();Grid.SetColumn(status,1);top.Children.Add(status);
        Grid.SetRow(top,0);page.Children.Add(top);

        var middle=new Grid{Margin=new Thickness(1)};
        middle.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1.35,GridUnitType.Star)});
        middle.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1,GridUnitType.Star)});
        var optimize=CreateOptimizationPanel();Grid.SetColumn(optimize,0);middle.Children.Add(optimize);
        var hardware=CreateHardwarePanel();Grid.SetColumn(hardware,1);middle.Children.Add(hardware);
        Grid.SetRow(middle,1);page.Children.Add(middle);

        var bottom=new Grid{Margin=new Thickness(1)};
        bottom.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1.22,GridUnitType.Star)});
        bottom.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(.9,GridUnitType.Star)});
        bottom.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1.18,GridUnitType.Star)});
        var performance=CreatePerformancePanel();Grid.SetColumn(performance,0);bottom.Children.Add(performance);
        var modes=CreateModesPanel();Grid.SetColumn(modes,1);bottom.Children.Add(modes);
        var tools=CreateQuickToolsPanel();Grid.SetColumn(tools,2);bottom.Children.Add(tools);
        Grid.SetRow(bottom,2);page.Children.Add(bottom);
        _content.Children.Add(page);
        RefreshDashboardSystemInfo();RefreshLiveMetrics();ApplyHardwareTelemetryToDashboard();
    }

    private Border CyberPanel(UIElement child,bool purple=false,double padding=14)
    {
        var borderBrush=new LinearGradientBrush();
        borderBrush.StartPoint=new Point(0,0);borderBrush.EndPoint=new Point(1,1);
        borderBrush.GradientStops.Add(new GradientStop(BrushFrom("#00CFFF").Color,0));
        borderBrush.GradientStops.Add(new GradientStop(BrushFrom("#1D65BC").Color,.48));
        borderBrush.GradientStops.Add(new GradientStop(BrushFrom(purple?"#9A35FF":"#176FA6").Color,1));
        return new Border{Background=new LinearGradientBrush(BrushFrom("#071326").Color,BrushFrom("#030916").Color,90),BorderBrush=borderBrush,BorderThickness=new Thickness(1),CornerRadius=new CornerRadius(13),Padding=new Thickness(padding),Margin=new Thickness(4),Child=child,Effect=new DropShadowEffect{Color=Color.FromRgb(purple?(byte)112:(byte)0,purple?(byte)35:(byte)135,255),BlurRadius=15,ShadowDepth=0,Opacity=.16}};
    }

    private TextBlock CyberLabel(string text,double size=12,Brush? color=null,FontWeight? weight=null)
        => new(){Text=text,FontSize=size,Foreground=color??MainText,FontWeight=weight??FontWeights.Normal,TextWrapping=TextWrapping.Wrap};

    private UIElement CreateHeroBanner()
    {
        var grid=new Grid{ClipToBounds=true};
        grid.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1.05,GridUnitType.Star)});
        grid.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(2.25,GridUnitType.Star)});
        grid.Background=new LinearGradientBrush(BrushFrom("#05285C").Color,BrushFrom("#080A25").Color,0);
        var beams=new Canvas{IsHitTestVisible=false};
        beams.Children.Add(new Polygon{Points=new PointCollection{new Point(0,0),new Point(370,0),new Point(270,35),new Point(0,120)},Fill=BrushFrom("#0C4FA1"),Opacity=.22});
        beams.Children.Add(new Polygon{Points=new PointCollection{new Point(500,0),new Point(900,0),new Point(650,190),new Point(440,190)},Fill=BrushFrom("#0B2F76"),Opacity=.25});
        beams.Children.Add(new Polygon{Points=new PointCollection{new Point(0,170),new Point(310,170),new Point(390,130),new Point(0,130)},Fill=BrushFrom("#6A20CB"),Opacity=.14});
        Grid.SetColumnSpan(beams,2);grid.Children.Add(beams);
        var pc=CreatePcArtwork();Grid.SetColumn(pc,0);grid.Children.Add(pc);
        var textStack=new StackPanel{VerticalAlignment=VerticalAlignment.Center,Margin=new Thickness(8,0,10,0)};
        textStack.Children.Add(new TextBlock{Text="Seu PC no Máximo!",Foreground=MainText,FontSize=31,FontWeight=FontWeights.Black,FontStyle=FontStyles.Italic,TextTrimming=TextTrimming.CharacterEllipsis});
        textStack.Children.Add(new TextBlock{Text="Analise, otimize e jogue com o melhor desempenho.",Foreground=BrushFrom("#D9E9FF"),FontSize=15,Margin=new Thickness(2,9,0,0),TextWrapping=TextWrapping.Wrap});
        Grid.SetColumn(textStack,1);grid.Children.Add(textStack);
        return CyberPanel(grid, true, 0);
    }

    private UIElement CreatePcArtwork()
    {
        var canvas=new Canvas{HorizontalAlignment=HorizontalAlignment.Center,VerticalAlignment=VerticalAlignment.Center,Width=220,Height=158};
        var glow=new Ellipse{Width=180,Height=140,Fill=new RadialGradientBrush(BrushFrom("#265EFF").Color,Colors.Transparent),Opacity=.38};
        Canvas.SetLeft(glow,15);Canvas.SetTop(glow,8);canvas.Children.Add(glow);
        var tower=new Border{Width=104,Height=144,CornerRadius=new CornerRadius(9),Background=new LinearGradientBrush(BrushFrom("#102844").Color,BrushFrom("#040A18").Color,0),BorderBrush=BrushFrom("#2D9BFF"),BorderThickness=new Thickness(2),Effect=new DropShadowEffect{Color=Color.FromRgb(0,155,255),BlurRadius=22,ShadowDepth=0,Opacity=.6}};
        var inner=new Grid{Margin=new Thickness(8)};
        inner.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1,GridUnitType.Star)});
        inner.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(26)});
        var fans=new StackPanel{VerticalAlignment=VerticalAlignment.Center};
        for(int i=0;i<3;i++)
        {
            var fan=new Grid{Width=43,Height=43,Margin=new Thickness(0,2,0,2)};
            fan.Children.Add(new Ellipse{Stroke=new LinearGradientBrush(BrushFrom("#00E5FF").Color,BrushFrom("#9C36FF").Color,45),StrokeThickness=4,Fill=BrushFrom("#07142B"),Effect=new DropShadowEffect{Color=Color.FromRgb(60,80,255),BlurRadius=10,ShadowDepth=0,Opacity=.65}});
            fan.Children.Add(new Ellipse{Width=23,Height=23,Stroke=BrushFrom("#31C9FF"),StrokeThickness=2,Fill=new RadialGradientBrush(BrushFrom("#3A42B8").Color,BrushFrom("#07142B").Color)});
            fans.Children.Add(fan);
        }
        inner.Children.Add(fans);
        var side=new StackPanel{VerticalAlignment=VerticalAlignment.Center};
        for(int i=0;i<5;i++)side.Children.Add(new Border{Height=4,Width=15,Background=BrushFrom(i%2==0?"#20CFFF":"#963BFF"),Margin=new Thickness(0,3,0,3),CornerRadius=new CornerRadius(2)});
        Grid.SetColumn(side,1);inner.Children.Add(side);tower.Child=inner;
        Canvas.SetLeft(tower,56);Canvas.SetTop(tower,7);canvas.Children.Add(tower);
        var light=new Polygon{Points=new PointCollection{new Point(25,145),new Point(190,145),new Point(215,157),new Point(5,157)},Fill=new LinearGradientBrush(BrushFrom("#006DFF").Color,BrushFrom("#992EFF").Color,0),Opacity=.65};
        canvas.Children.Add(light);return canvas;
    }

    private UIElement CreateSystemStatusPanel()
    {
        var body=new StackPanel();
        body.Children.Add(CyberLabel("▣  STATUS DO SISTEMA",14,MainText,FontWeights.Bold));
        body.Children.Add(new Border{Height=1,Background=BrushFrom("#17436B"),Margin=new Thickness(0,10,0,13)});
        var row=new StackPanel{Orientation=Orientation.Horizontal,VerticalAlignment=VerticalAlignment.Center};
        row.Children.Add(new TextBlock{Text="✓",FontSize=41,Foreground=Green,FontWeight=FontWeights.Black,Margin=new Thickness(0,0,12,0),VerticalAlignment=VerticalAlignment.Center});
        var statusText=new StackPanel{VerticalAlignment=VerticalAlignment.Center};
        _dashboardStatus=CyberLabel("MONITORAMENTO ATIVO",15,Green,FontWeights.Black);
        statusText.Children.Add(_dashboardStatus);
        statusText.Children.Add(CyberLabel("Leituras locais do computador.",10,BrushFrom("#C8D9EB")));
        row.Children.Add(statusText);body.Children.Add(row);
        var pulse=new Border{Height=8,CornerRadius=new CornerRadius(5),Background=new LinearGradientBrush(BrushFrom("#00E98A").Color,BrushFrom("#00CEFF").Color,0),Margin=new Thickness(2,16,2,0)};
        body.Children.Add(pulse);
        body.Children.Add(CyberLabel("Atualização a cada segundo",9,Muted));
        return CyberPanel(body,true,14);
    }

    private UIElement CreateOptimizationPanel()
    {
        var root=new Grid();
        root.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(220)});
        root.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1,GridUnitType.Star)});
        var left=new StackPanel{VerticalAlignment=VerticalAlignment.Center,HorizontalAlignment=HorizontalAlignment.Center};
        var ring=new Grid{Width=190,Height=190};
        ring.Children.Add(new Ellipse{Stroke=BrushFrom("#0D3D73"),StrokeThickness=13,Fill=Brushes.Transparent});
        ring.Children.Add(new Ellipse{Margin=new Thickness(8),Stroke=new LinearGradientBrush(BrushFrom("#00DFFF").Color,BrushFrom("#14E77D").Color,45),StrokeThickness=6,Fill=Brushes.Transparent,Effect=new DropShadowEffect{Color=Color.FromRgb(0,175,255),BlurRadius=14,ShadowDepth=0,Opacity=.45}});
        ring.Children.Add(new Ellipse{Margin=new Thickness(20),Stroke=BrushFrom("#1D4F84"),StrokeThickness=1,Fill=new RadialGradientBrush(BrushFrom("#0D2E59").Color,BrushFrom("#030916").Color)});
        ring.Children.Add(new TextBlock{Text="🚀",FontSize=53,HorizontalAlignment=HorizontalAlignment.Center,VerticalAlignment=VerticalAlignment.Center});
        left.Children.Add(ring);
        left.Children.Add(CyberLabel("PRONTO PARA OTIMIZAR",13,MainText,FontWeights.Black));
        Grid.SetColumn(left,0);root.Children.Add(left);

        var right=new StackPanel{VerticalAlignment=VerticalAlignment.Center,Margin=new Thickness(8,0,4,0)};
        var title=new StackPanel{Orientation=Orientation.Horizontal};
        title.Children.Add(new TextBlock{Text="ϟ",Foreground=Accent,FontSize=34,FontWeight=FontWeights.Black,Margin=new Thickness(0,0,9,0)});
        title.Children.Add(CyberLabel("Otimização Inteligente",19,MainText,FontWeights.Black));
        right.Children.Add(title);
        right.Children.Add(CyberLabel("Analise seu sistema e aplique ajustes adequados ao seu hardware e aos seus jogos.",12,BrushFrom("#C7D9ED")));
        string[] bullets={"Verificar hardware e drivers","Revisar configurações do Windows","Ajustar perfil de energia para jogos","Identificar arquivos temporários"};
        foreach(var item in bullets)
        {
            var line=new StackPanel{Orientation=Orientation.Horizontal,Margin=new Thickness(0,5,0,0)};
            line.Children.Add(new TextBlock{Text="✓",Foreground=Green,FontSize=16,FontWeight=FontWeights.Black,Margin=new Thickness(0,0,9,0)});
            line.Children.Add(CyberLabel(item,12,MainText));
            right.Children.Add(line);
        }
        var start=new Button{Content="▶   INICIAR OTIMIZAÇÃO",Height=48,Margin=new Thickness(0,13,0,0),Background=new LinearGradientBrush(BrushFrom("#075DFF").Color,BrushFrom("#00BCEB").Color,0),BorderBrush=BrushFrom("#00DFFF"),BorderThickness=new Thickness(1),Foreground=Brushes.White,FontSize=15,FontWeight=FontWeights.Black,Effect=new DropShadowEffect{Color=Color.FromRgb(0,160,255),BlurRadius=17,ShadowDepth=0,Opacity=.5}};
        start.Click+=(_,_)=>Navigate("Otimização automática");right.Children.Add(start);
        Grid.SetColumn(right,1);root.Children.Add(right);
        return CyberPanel(root,false,12);
    }

    private UIElement CreateHardwarePanel()
    {
        var body=new StackPanel();
        body.Children.Add(CyberLabel("▣  INFORMAÇÕES DO HARDWARE",15,MainText,FontWeights.Black));
        body.Children.Add(new Border{Height=1,Background=BrushFrom("#17436B"),Margin=new Thickness(0,9,0,7)});
        body.Children.Add(HardwareInfoRow("▣","CPU",out _systemCpu));
        body.Children.Add(new Border{Height=1,Background=BrushFrom("#17314E"),Margin=new Thickness(0,2,0,2)});
        body.Children.Add(HardwareInfoRow("▰","GPU",out _systemGpu));
        body.Children.Add(new Border{Height=1,Background=BrushFrom("#17314E"),Margin=new Thickness(0,2,0,2)});
        body.Children.Add(HardwareInfoRow("▤","RAM",out _systemRam));
        body.Children.Add(new Border{Height=1,Background=BrushFrom("#17314E"),Margin=new Thickness(0,2,0,2)});
        body.Children.Add(HardwareInfoRow("▱","Armazenamento",out _systemDriveInfo));
        _systemOs=null;_systemDriver=null;
        return CyberPanel(body,true,13);
    }

    private UIElement HardwareInfoRow(string icon,string title,out TextBlock value)
    {
        var grid=new Grid{MinHeight=49,Margin=new Thickness(0,2,0,2)};
        grid.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(42)});
        grid.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(118)});
        grid.ColumnDefinitions.Add(new ColumnDefinition{Width=new GridLength(1,GridUnitType.Star)});
        grid.Children.Add(new TextBlock{Text=icon,Foreground=Accent,FontSize=24,FontWeight=FontWeights.Bold,VerticalAlignment=VerticalAlignment.Center,HorizontalAlignment=HorizontalAlignment.Center});
        var name=CyberLabel(title,12,MainText,FontWeights.Bold);name.VerticalAlignment=VerticalAlignment.Center;Grid.SetColumn(name,1);grid.Children.Add(name);
        value=CyberLabel("Detectando...",12,BrushFrom("#DDEBFA"),FontWeights.SemiBold);value.VerticalAlignment=VerticalAlignment.Center;Grid.SetColumn(value,2);grid.Children.Add(value);
        return grid;
    }

    private UIElement CreatePerformancePanel()
    {
        var body=new StackPanel();
        body.Children.Add(CyberLabel("◉  DESEMPENHO EM TEMPO REAL",14,MainText,FontWeights.Black));
        body.Children.Add(CyberLabel("Uso atual dos componentes • leituras do sistema e do driver",9,Muted));
        var graph=new Grid{Height=94,Margin=new Thickness(0,7,0,7),Background=BrushFrom("#061328"),ClipToBounds=true};
        graph.Children.Add(new Border{BorderBrush=BrushFrom("#173655"),BorderThickness=new Thickness(0,0,0,1),VerticalAlignment=VerticalAlignment.Bottom,Height=1});
        _cpuChart=new Canvas{Background=Brushes.Transparent,ClipToBounds=true};
        _gpuChart=new Canvas{Background=Brushes.Transparent,ClipToBounds=true};
        graph.Children.Add(_cpuChart);graph.Children.Add(_gpuChart);body.Children.Add(graph);
        var values=new UniformGrid{Columns=5};
        values.Children.Add(PerformanceValue("CPU",out _cpuValue));
        values.Children.Add(PerformanceValue("GPU",out _gpuValue));
        values.Children.Add(PerformanceValue("RAM",out _ramValue));
        values.Children.Add(PerformanceValue("TEMP CPU",out _cpuTempValue));
        values.Children.Add(PerformanceValue("TEMP GPU",out _gpuTempValue));
        body.Children.Add(values);
        return CyberPanel(body,false,12);
    }

    private UIElement PerformanceValue(string label,out TextBlock value)
    {
        var block=new StackPanel{HorizontalAlignment=HorizontalAlignment.Center,Margin=new Thickness(1,0,1,0)};
        block.Children.Add(CyberLabel(label,9,BrushFrom("#8FB1D3"),FontWeights.Bold));
        value=CyberLabel("N/D",17,MainText,FontWeights.Black);value.HorizontalAlignment=HorizontalAlignment.Center;block.Children.Add(value);
        return block;
    }

    private UIElement CreateModesPanel()
    {
        var body=new StackPanel();
        body.Children.Add(CyberLabel("◈  MODOS DE DESEMPENHO",14,MainText,FontWeights.Black));
        body.Children.Add(CyberLabel("Selecione um plano de energia do Windows.",9,Muted));
        _profileGamerOption=PowerModeOption("🎮","Modo Gamer","Alto desempenho para jogos");
        _profileBalanced=new RadioButton{GroupName="PowerModes",Content=PowerModeContent("◉","Modo Equilibrado","Desempenho e estabilidade"),Tag="balanced"};
        _profileEco=new RadioButton{GroupName="PowerModes",Content=PowerModeContent("▱","Modo Economia","Menor consumo de energia"),Tag="eco"};
        _profileGamerOption.Checked+=async(_,_)=>{if(!_syncingPowerModes)await ApplyPowerModeAsync(_profileGamerOption,"8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c","Alto desempenho");};
        _profileBalanced.Checked+=async(_,_)=>{if(!_syncingPowerModes)await ApplyPowerModeAsync(_profileBalanced,"381b4222-f694-41f0-9685-ff5bb260df2e","Equilibrado");};
        _profileEco.Checked+=async(_,_)=>{if(!_syncingPowerModes)await ApplyPowerModeAsync(_profileEco,"a1841308-3541-4fab-bc81-f71556f20b4a","Economia de energia");};
        body.Children.Add(_profileGamerOption);body.Children.Add(_profileBalanced);body.Children.Add(_profileEco);
        var note=CyberLabel("O plano original é salvo para restauração.",9,Muted);note.Margin=new Thickness(2,8,0,0);body.Children.Add(note);
        _=SyncPowerModesAsync();
        return CyberPanel(body,true,12);
    }

    private UIElement PowerModeContent(string icon,string title,string subtitle)
    {
        var row=new StackPanel{Orientation=Orientation.Horizontal,VerticalAlignment=VerticalAlignment.Center};
        row.Children.Add(new TextBlock{Text=icon,FontSize=21,Foreground=Accent,Margin=new Thickness(2,0,11,0),VerticalAlignment=VerticalAlignment.Center});
        var text=new StackPanel{VerticalAlignment=VerticalAlignment.Center};
        text.Children.Add(CyberLabel(title,11,MainText,FontWeights.Bold));
        text.Children.Add(CyberLabel(subtitle,9,Muted));
        row.Children.Add(text);return row;
    }

    private RadioButton PowerModeOption(string icon,string title,string subtitle)
    {
        return new RadioButton{GroupName="PowerModes",Content=PowerModeContent(icon,title,subtitle),Tag="gamer"};
    }

    private async Task SyncPowerModesAsync()
    {
        try
        {
            var active=await _optimizer.GetActivePowerPlanGuidAsync();
            _syncingPowerModes=true;
            if(_profileGamerOption!=null)_profileGamerOption.IsChecked=string.Equals(active,"8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c",StringComparison.OrdinalIgnoreCase);
            if(_profileBalanced!=null)_profileBalanced.IsChecked=string.Equals(active,"381b4222-f694-41f0-9685-ff5bb260df2e",StringComparison.OrdinalIgnoreCase);
            if(_profileEco!=null)_profileEco.IsChecked=string.Equals(active,"a1841308-3541-4fab-bc81-f71556f20b4a",StringComparison.OrdinalIgnoreCase);
        }
        catch(Exception ex){AppLogger.Write("Não foi possível identificar o plano ativo: "+ex.Message,"WARN");}
        finally{_syncingPowerModes=false;}
    }

    private async Task ApplyPowerModeAsync(RadioButton? selected,string guid,string label)
    {
        if(selected==null)return;
        var confirm=MessageBox.Show(this,"Aplicar o plano de energia "+label+"?\\n\\nO plano que estava ativo será salvo e poderá ser restaurado na área de ajustes manuais.","Confirmar perfil",MessageBoxButton.YesNo,MessageBoxImage.Question);
        if(confirm!=MessageBoxResult.Yes){await SyncPowerModesAsync();return;}
        try
        {
            SetStatus("Aplicando plano de energia: "+label+"...");
            var result=await _optimizer.SetPowerPlanByGuidAsync(guid,label);
            SetStatus("Plano aplicado: "+label);
            MessageBox.Show(this,result,"EXTREME PERFORMANCE",MessageBoxButton.OK,MessageBoxImage.Information);
        }
        catch(Exception ex){ShowError(ex);await SyncPowerModesAsync();}
    }

    private UIElement CreateQuickToolsPanel()
    {
        var body=new StackPanel();
        body.Children.Add(CyberLabel("✦  FERRAMENTAS RÁPIDAS",14,MainText,FontWeights.Black));
        body.Children.Add(CyberLabel("Atalhos para tarefas que o programa realmente executa.",9,Muted));
        var tools=new UniformGrid{Columns=4,Margin=new Thickness(0,8,0,0)};
        tools.Children.Add(QuickTool("🚀","Limpeza\\nRápida",()=>Navigate("Manutenção")));
        tools.Children.Add(QuickTool("⚙","Ajustes\\nde Jogos",()=>Navigate("Otimização manual")));
        tools.Children.Add(QuickTool("🛡","Criar Ponto\\nde Restauração",async()=>{
            var yes=MessageBox.Show(this,"Criar um ponto de restauração do Windows antes de futuras alterações?","Ponto de restauração",MessageBoxButton.YesNo,MessageBoxImage.Question);
            if(yes==MessageBoxResult.Yes){var result=await _optimizer.CreateRestorePointAsync();MessageBox.Show(this,result,"EXTREME PERFORMANCE",MessageBoxButton.OK,MessageBoxImage.Information);}
        }));
        tools.Children.Add(QuickTool("▥","Benchmark",()=>Navigate("Benchmark")));
        body.Children.Add(tools);
        return CyberPanel(body,true,12);
    }

    private Button QuickTool(string icon,string label,Action action)
    {
        var content=new StackPanel{HorizontalAlignment=HorizontalAlignment.Center,VerticalAlignment=VerticalAlignment.Center};
        content.Children.Add(new TextBlock{Text=icon,FontSize=25,Foreground=Accent,HorizontalAlignment=HorizontalAlignment.Center,Margin=new Thickness(0,0,0,6)});
        content.Children.Add(CyberLabel(label,10,MainText,FontWeights.SemiBold));
        var button=new Button{Content=content,Height=104,Margin=new Thickness(3),Padding=new Thickness(3),Background=new LinearGradientBrush(BrushFrom("#0D2140").Color,BrushFrom("#061326").Color,90),BorderBrush=BrushFrom("#225E9D"),BorderThickness=new Thickness(1),Cursor=System.Windows.Input.Cursors.Hand};
        button.Click+=async(_,_)=>{button.IsEnabled=false;try{action();}catch(Exception ex){ShowError(ex);}finally{button.IsEnabled=true;}};
        return button;
    }

    private Button QuickTool(string icon,string label,Func<Task> action)
    {
        var content=new StackPanel{HorizontalAlignment=HorizontalAlignment.Center,VerticalAlignment=VerticalAlignment.Center};
        content.Children.Add(new TextBlock{Text=icon,FontSize=25,Foreground=Accent,HorizontalAlignment=HorizontalAlignment.Center,Margin=new Thickness(0,0,0,6)});
        content.Children.Add(CyberLabel(label,10,MainText,FontWeights.SemiBold));
        var button=new Button{Content=content,Height=104,Margin=new Thickness(3),Padding=new Thickness(3),Background=new LinearGradientBrush(BrushFrom("#0D2140").Color,BrushFrom("#061326").Color,90),BorderBrush=BrushFrom("#225E9D"),BorderThickness=new Thickness(1),Cursor=System.Windows.Input.Cursors.Hand};
        button.Click+=async(_,_)=>{button.IsEnabled=false;try{await action();}catch(Exception ex){ShowError(ex);}finally{button.IsEnabled=true;}};
        return button;
    }

'@
ReplaceMethod $main '    private void ShowDashboard()' '    private Border MetricPanel(' $dashboard

# Keep dashboard status honest and update values live; no synthetic global score or fake "optimized" label.
ReplaceOnce $main '            if (_cpuValue != null) _cpuValue.Text = $"{snapshot.CpuPercent:0}%";' ('            if (_cpuValue != null) _cpuValue.Text = $"{snapshot.CpuPercent:0}%";' + $nl + '            if (_status != null) _status.Text = $"CPU {snapshot.CpuPercent:0}%  •  RAM {snapshot.MemoryPercent:0}%  •  Dados locais atualizados";' + $nl + '            if (_dashboardStatus != null) { bool elevated = snapshot.CpuPercent >= 90 || snapshot.MemoryPercent >= 92; _dashboardStatus.Text = elevated ? "CARGA ELEVADA DETECTADA" : "MONITORAMENTO ATIVO"; _dashboardStatus.Foreground = elevated ? Yellow : Green; }')
ReplaceOnce $main '            if (_gpuValue != null) _gpuValue.Text = h.GpuLoadPercent.HasValue ? $"{h.GpuLoadPercent.Value:0}%" : "N/D";' ('            if (_gpuValue != null) _gpuValue.Text = h.GpuLoadPercent.HasValue ? $"{h.GpuLoadPercent.Value:0}%" : "N/D";' + $nl + '            if (_gpuChart != null && h.GpuLoadPercent.HasValue) { _gpuHistory.Enqueue(h.GpuLoadPercent.Value); while (_gpuHistory.Count > 56) _gpuHistory.Dequeue(); }')

# About route with real version and limitations.
$about=@'
    private void ShowAbout()
    {
        var stack=PageStack();
        var identity=Card("EXTREME PERFORMANCE  •  CYBER GAMING EDITION","Ferramentas locais de diagnóstico e otimização para Windows.");
        Add(identity,Value("Versão 1.4.0",18));
        Add(identity,Label("O programa monitora métricas reais quando o Windows, o driver ou o sensor fornecem esses dados. Valores indisponíveis são exibidos como N/D."));
        Add(identity,Label("Nenhuma pontuação de FPS é inventada. O benchmark atual é sintético e não substitui medições dentro de cada jogo."));
        stack.Children.Add(identity);
        var safety=Card("SEGURANÇA E RESTAURAÇÃO","As alterações de energia guardam o plano original. Os ajustes disponíveis mostram confirmação antes de alterar o Windows.");
        Add(safety,Label("O aplicativo não desativa Defender, Firewall, UAC, Windows Update ou proteções anti-cheat, nem aplica overclock ou tensão."));
        stack.Children.Add(safety);
        var details=Card("INFORMAÇÕES DA APLICAÇÃO");
        Add(details,Label("Windows x64 • WPF • .NET 10"));
        Add(details,Label("Desenvolvido para análise local, transparência das alterações e reversão sempre que tecnicamente possível."));
        stack.Children.Add(details);
        SetPage("Sobre o Programa","Identidade, versão e informações de funcionamento.",stack);
    }

'@
ReplaceMethod $main '    private void ShowSystemDiagnostics()' '    private void ShowSystemDiagnostics()' $about

# Extend the power service with guarded, backed-up modes (Gamer / Balanced / Power Saver).
$svc=Join-Path $root 'Services/OptimizationService.cs'
$power=@'
    public async Task<string?> GetActivePowerPlanGuidAsync() => await GetPowerPlanGuidAsync();

    public async Task<string> SetPowerPlanByGuidAsync(string guid, string displayName)
    {
        var allowed = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
        {
            [HighPerformanceGuid] = "Alto desempenho",
            [BalancedGuid] = "Equilibrado",
            ["a1841308-3541-4fab-bc81-f71556f20b4a"] = "Economia de energia"
        };
        if (!allowed.TryGetValue(guid, out var safeName))
            throw new ArgumentException("Plano de energia não permitido.", nameof(guid));

        var current = await GetPowerPlanGuidAsync();
        var state = LoadState();
        if (state.OriginalPowerPlanGuid == null && current != null)
        {
            state.OriginalPowerPlanGuid = current;
            SaveState(state);
        }

        var result = await CommandRunner.RunAsync("powercfg.exe", "/setactive " + guid, 15000);
        if (result.ExitCode != 0)
            throw new InvalidOperationException((result.Error + Environment.NewLine + result.Output).Trim());

        AppLogger.Write("Plano de energia alterado para " + safeName);
        return "Plano aplicado: " + safeName + Environment.NewLine +
               "O plano anterior foi salvo para restauração.";
    }

'@
ReplaceOnce $svc '    public async Task<string> RestorePowerPlanAsync()' ($power+'    public async Task<string> RestorePowerPlanAsync()')

# Update version and the workflow-generated source package README.
$p=Join-Path $root 'ExtremePerformance.csproj'
$project=[IO.File]::ReadAllText($p).Replace('<Version>1.3.1</Version>','<Version>1.4.0</Version>').Replace('<FileVersion>1.3.1.0</FileVersion>','<FileVersion>1.4.0.0</FileVersion>')
[IO.File]::WriteAllText($p,$project,[Text.UTF8Encoding]::new($false))
$readme=@'
# EXTREME PERFORMANCE 1.4.0 — CYBER GAMING EDITION

Full-bleed, frameless WPF interface inspired by the approved cyber gaming mockup: navy/black canvas, neon cyan and purple borders, custom header controls, left navigation, hero PC artwork, optimization panel, hardware, live performance, real Windows power profiles and quick tools.

The dashboard displays live CPU/RAM/network data from Windows and GPU/temperature readings when supported by the installed driver/sensors. Missing readings remain N/D. It does not fabricate FPS, system health scores or optimization results.

The dashboard mode selector applies Windows High Performance, Balanced or Power Saver plans. The prior active plan is saved before the first change and can be restored in Manual Tuning. Quick actions navigate to existing pages or invoke the actual restore-point creation process with confirmation.

The application does not disable security protections, Windows Update or anti-cheat services and does not apply BIOS, voltage or overclock changes.
'@
[IO.File]::WriteAllText((Join-Path $root 'README.md'),$readme,[Text.UTF8Encoding]::new($false))
Write-Host 'CYBER_REFERENCE_DESIGN_PATCH_OK'
