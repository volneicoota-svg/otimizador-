$ErrorActionPreference = 'Stop'
$root = 'src'
$appPath = Join-Path $root 'App.xaml'
$mainPath = Join-Path $root 'MainWindow.xaml.cs'
if (!(Test-Path $appPath) -or !(Test-Path $mainPath)) { throw 'Arquivos WPF esperados não encontrados; patch de identidade cancelado.' }

$app = @'
<Application x:Class="ExtremePerformance.App" xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" StartupUri="MainWindow.xaml">
 <Application.Resources>
  <Color x:Key="AccentColor">#FF3045</Color><SolidColorBrush x:Key="Accent" Color="{StaticResource AccentColor}"/>
  <SolidColorBrush x:Key="Background" Color="#09090D"/><SolidColorBrush x:Key="Panel" Color="#141419"/><SolidColorBrush x:Key="PanelAlt" Color="#1B1B23"/><SolidColorBrush x:Key="Line" Color="#3A2028"/>
  <SolidColorBrush x:Key="MainText" Color="#F5F2F3"/><SolidColorBrush x:Key="MutedText" Color="#A69AA0"/><SolidColorBrush x:Key="Green" Color="#58D6A3"/><SolidColorBrush x:Key="Yellow" Color="#F2C66D"/><SolidColorBrush x:Key="Red" Color="#FF5267"/>
  <Style TargetType="Button"><Setter Property="Foreground" Value="#F5F2F3"/><Setter Property="Background" Value="#1B1B23"/><Setter Property="BorderBrush" Value="#512630"/><Setter Property="BorderThickness" Value="1"/><Setter Property="Padding" Value="12,8"/><Setter Property="FontFamily" Value="Segoe UI"/><Setter Property="FontWeight" Value="SemiBold"/><Setter Property="Cursor" Value="Hand"/>
   <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="Surface" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="8" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="{TemplateBinding VerticalContentAlignment}"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Surface" Property="Background" Value="#292027"/><Setter TargetName="Surface" Property="BorderBrush" Value="#FF3045"/></Trigger><Trigger Property="IsPressed" Value="True"><Setter TargetName="Surface" Property="Background" Value="#3A2028"/></Trigger><Trigger Property="IsEnabled" Value="False"><Setter TargetName="Surface" Property="Opacity" Value="0.45"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
  </Style>
 </Application.Resources>
</Application>
'@
[IO.File]::WriteAllText($appPath, $app, [Text.UTF8Encoding]::new($false))

$s = [IO.File]::ReadAllText($mainPath)
$map = @{
 '#23D7F2'='#FF3045'; '#00D9FF'='#FF3045'; '#00D8FF'='#FF3045'; '#00AFCF'='#D9273B'; '#225E9D'='#6B2632';
 '#17436B'='#54202A'; '#17314E'='#3A2028'; '#174A78'='#3A2028'; '#0D2140'='#241319'; '#061326'='#100D11';
 '#0D1522'='#141419'; '#071326'='#141419'; '#0B1B32'='#1B1B23'; '#111E2D'='#1B1B23'; '#1D3448'='#3A2028'; '#EAF7FF'='#F5F2F3';
 '#EFF7FF'='#F5F2F3'; '#F4F8FF'='#F5F2F3'; '#8AA6BC'='#A69AA0'; '#9AB4D0'='#A69AA0'; '#9BAFC3'='#A69AA0'; '#39F4BF'='#58D6A3';
 '#FFD166'='#F2C66D'; '#13E86B'='#58D6A3'; '#FF5F86'='#FF5267'; '#142235'='#1B1B23'; '#2B4660'='#512630';
 '#1B3048'='#292027'; '#23405A'='#3A2028'; '#080D16'='#09090D'; '#101927'='#141419';
 '#23384E'='#3A2028'; '#55D6A7'='#58D6A3'; '#E8BD68'='#F2C66D';
 '#F07C89'='#FF5267'; '#030711'='#09090D'; '#0B1421'='#100D11'; '#8FB1D3'='#B8AAB0'; '#DDEBFA'='#F5F2F3';
 '#00CFFF'='#FF3045'; '#1D65BC'='#6B2632'; '#9A35FF'='#8C2638'; '#176FA6'='#54202A'; '#05285C'='#241319'; '#080A25'='#100D11'; '#0C4FA1'='#6B2632'; '#0B2F76'='#3A2028'; '#6A20CB'='#8C2638'; '#265EFF'='#8C2638'; '#102844'='#241319'; '#040A18'='#09090D'; '#2D9BFF'='#FF5267'; '#00E5FF'='#FF5267'; '#9C36FF'='#8C2638'; '#31C9FF'='#FF5267'; '#3A42B8'='#54202A'; '#20CFFF'='#FF5267'; '#963BFF'='#8C2638'; '#006DFF'='#8C2638'; '#992EFF'='#8C2638'; '#00E98A'='#58D6A3'; '#00CEFF'='#FF5267'; '#0D3D73'='#3A2028'; '#14E77D'='#58D6A3'; '#1D4F84'='#54202A'; '#0D2E59'='#241319'; '#075DFF'='#8C2638'; '#00BCEB'='#FF5267'; '#061328'='#100D11'; '#173655'='#3A2028'; '#18B8F2'='#FF5267'; '#20C7E9'='#FF5267'; '#C34BFF'='#8C2638'; '#160C35'='#241319'; '#8C31FF'='#8C2638'; '#0B2B3A'='#241319'; '#1A2B3C'='#3A2028'; '#1A2A3B'='#3A2028'; '#1C2A3A'='#3A2028'; '#171E28'='#141419'; '#24435A'='#3A2028';

}
foreach ($key in $map.Keys) { $s = $s.Replace($key, $map[$key]) }
$s = $s.Replace('CYBER GAMING EDITION', 'REDLINE GAMING EDITION')
$s = $s.Replace('CYBER EDITION', 'REDLINE EDITION')
[IO.File]::WriteAllText($mainPath, $s, [Text.UTF8Encoding]::new($false))
Write-Host 'REDLINE_BRAND_PATCH_OK'
