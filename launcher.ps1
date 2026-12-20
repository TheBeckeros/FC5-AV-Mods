param([string]$Folder,[string]$Preview,[switch]$TestUI)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase
$root=Join-Path $env:LOCALAPPDATA 'AV-FC5'
$default=Join-Path $root 'FCModInstaller'
$config=Join-Path $root 'launcher.json'
$custom=[bool]$Folder
$auto=$true
$apply=!$custom
if (!$Folder) { $Folder=$default }
if (!$Preview -and (Test-Path -LiteralPath $config)) {
    try {
        $saved=Get-Content -Raw -Encoding UTF8 -LiteralPath $config | ConvertFrom-Json
        if (!$custom -and $saved.Folder) { $Folder=$saved.Folder }
        if ($Folder -eq $saved.Folder) { $auto=[bool]$saved.Auto; $apply=[bool]$saved.Apply }
    } catch {}
}
$xml=@'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Title="AV Mods   /   Far Cry 5" Width="800" Height="690" MinWidth="690" MinHeight="540" WindowStartupLocation="CenterScreen" Background="#11161C" Foreground="#F6F8FA" FontFamily="Segoe UI" FontSize="14">
<Window.Resources>
 <Style TargetType="Button">
  <Setter Property="Background" Value="#283540"/><Setter Property="Foreground" Value="White"/>
  <Setter Property="Padding" Value="17,10"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FontWeight" Value="SemiBold"/>
  <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
   <Border Name="face" Background="{TemplateBinding Background}" CornerRadius="5" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
   <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="face" Property="Opacity" Value=".8"/></Trigger><Trigger Property="IsEnabled" Value="False"><Setter TargetName="face" Property="Opacity" Value=".42"/></Trigger></ControlTemplate.Triggers>
  </ControlTemplate></Setter.Value></Setter>
 </Style>
 <Style TargetType="CheckBox"><Setter Property="Foreground" Value="#DFE6EF"/><Setter Property="VerticalContentAlignment" Value="Center"/><Setter Property="Margin" Value="0,6,16,6"/></Style>
</Window.Resources>
<Grid Margin="26,20">
 <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
 <DockPanel Margin="0,0,0,16">
  <Button Name="Refresh" DockPanel.Dock="Right" Content="↻   Obnovit seznam" VerticalAlignment="Center"/>
  <StackPanel><TextBlock Foreground="#FFC264" FontWeight="Bold" FontSize="12" Text="FAR CRY 5    /    CO-OP"/><TextBlock Text="AV Mods" FontSize="31" FontWeight="Bold"/></StackPanel>
 </DockPanel>
 <StackPanel Grid.Row="1">
 <TextBlock Name="Status" Text="Připraveno ke kontrole" FontSize="16" FontWeight="SemiBold" TextWrapping="Wrap" MaxHeight="65"/>
 <TextBlock Name="Detail" Text="GitHub  ·  TheBeckeros/FC5-AV-Mods" Foreground="#ABBBCB" Margin="0,4,0,10" TextWrapping="Wrap"/>
 <ProgressBar Name="Bar" Height="3" Background="#2A3540" BorderThickness="0" Foreground="#FFC264"/>
 </StackPanel>
 <Border Grid.Row="2" Margin="0,10,0,10" Background="#19222B" CornerRadius="6" Padding="16,8">
  <Grid><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition/></Grid.RowDefinitions>
  <DockPanel Margin="0,4,12,8" TextBlock.Foreground="#A9BACB" TextBlock.FontSize="12"><TextBlock DockPanel.Dock="Right" Text="STAV V INSTALÁTORU"/><TextBlock Text="BALÍČEK"/></DockPanel>
  <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto"><StackPanel Name="Rows"/></ScrollViewer>
  </Grid>
 </Border>
 <WrapPanel Grid.Row="3"><CheckBox Name="Auto" Content="Kontrolovat při spuštění"/><CheckBox Name="Apply" Content="Automaticky aktualizovat balíčky"/></WrapPanel>
 <DockPanel Grid.Row="4" Margin="0,8,0,16">
  <Button Name="Browse" DockPanel.Dock="Right" Padding="12,6" Content="Změnit složku"/>
  <TextBlock Name="Path" TextTrimming="CharacterEllipsis" Foreground="#ABBBCB" VerticalAlignment="Center" Margin="0,0,12,0"/>
 </DockPanel>
 <DockPanel Grid.Row="5">
  <Button Name="Launch" DockPanel.Dock="Right" Background="#FFC264" Foreground="#141A20" Content="Spustit Mod Installer   →"/>
  <Button Name="Update" DockPanel.Dock="Left" Content="Aktualizovat nyní"/>
  <Button Name="Github" DockPanel.Dock="Left" Background="Transparent" Content="GitHub ↗" Foreground="#B6C7D7"/>
  <TextBlock/>
 </DockPanel>
</Grid>
</Window>
'@
$w=[Windows.Markup.XamlReader]::Parse($xml)
$w.MaxHeight=[System.Windows.SystemParameters]::WorkArea.Height
$ui=@{}
foreach ($id in 'Refresh','Status','Detail','Bar','Rows','Auto','Apply','Browse','Path','Launch','Update','Github') { $ui[$id]=$w.FindName($id) }
$ui.Auto.IsChecked=$auto
$ui.Apply.IsChecked=$apply
$ui.Apply.IsEnabled=$auto
$ui.Path.Text=$ui.Path.ToolTip=$Folder
function Save-Preferences {
    if ($Preview) {return}
    [void][IO.Directory]::CreateDirectory($root)
    @{Folder=$ui.Path.Text;Auto=$ui.Auto.IsChecked;Apply=$ui.Apply.IsChecked} | ConvertTo-Json | Set-Content -LiteralPath $config -Encoding UTF8
}
function Show-Packages($list) {
    $ui.Rows.Children.Clear()
    foreach ($r in $list) {
        $row=New-Object Windows.Controls.DockPanel
        $row.Margin='0,5,12,5'
        $state=New-Object Windows.Controls.TextBlock
        $state.Text=$r.State
        $state.Foreground=if ($r.State -eq 'Aktuální') {'#71D9B6'} else {'#FFC264'}
        [Windows.Controls.DockPanel]::SetDock($state,'Right')
        [void]$row.Children.Add($state)
        $name=New-Object Windows.Controls.TextBlock
        $name.Text=[IO.Path]::GetFileNameWithoutExtension($r.Name)
        [void]$row.Children.Add($name)
        [void]$ui.Rows.Children.Add($row)
    }
}
function Show-Local {
    $dir=Join-Path $ui.Path.Text 'ModifiedFilesFC5'
    $list=@(Get-ChildItem -LiteralPath $dir -Filter 'AV *.a3' -File -ErrorAction SilentlyContinue | ForEach-Object { [pscustomobject]@{Name=$_.Name;State='Místní'} })
    if (!$list.Count) {$list=@([pscustomobject]@{Name='Zatím žádné balíčky';State='Čeká na stažení'})}
    Show-Packages $list
}
$timer=New-Object Windows.Threading.DispatcherTimer
$timer.Interval=[timespan]::FromMilliseconds(150)
function Set-Working($busy) {
    $ui.Bar.IsIndeterminate=$busy
    foreach ($k in 'Browse','Refresh','Launch','Update') { $ui[$k].IsEnabled=!$busy }
}
function Start-Check([string]$mode) {
    if ($timer.IsEnabled) {return}
    Set-Working $true
    $ui.Status.Text=if ($mode -eq 'Apply') {'Kontroluji a stahuji změny…'} else {'Kontroluji GitHub…'}
    $ui.Detail.Text='První stažení může trvat několik minut. Profil a ostatní mody zůstanou zachované.'
    $script:job=[powershell]::Create()
    [void]$script:job.AddScript({
        param($dir,$target,$base,$mode)
        $ErrorActionPreference='Stop'
        try {
            . (Join-Path $dir 'updates.ps1')
            if ($mode -eq 'Apply' -and $target -eq (Join-Path $base 'FCModInstaller') -and !(Test-Path -LiteralPath (Join-Path $target 'FC5ModInstaller.exe'))) {
                & (Join-Path $dir 'setup.ps1') -InstallerOnly -NoLaunch -Root $base | Out-Null
            }
            Invoke-AVUpdate $target $mode
        } catch { [pscustomobject]@{Problem=$_.Exception.Message} }
    }).AddArgument($PSScriptRoot).AddArgument($ui.Path.Text).AddArgument($root).AddArgument($mode)
    $script:pending=$script:job.BeginInvoke()
    $timer.Start()
}
$timer.Add_Tick({
    if (!$script:pending.IsCompleted) {return}
    $timer.Stop()
    try {
        $result=$script:job.EndInvoke($script:pending) | Select-Object -Last 1
        if (!$result) { throw 'Nepodařilo se načíst výsledek.' }
        if ($result.Problem) { throw $result.Problem }
        Show-Packages $result.Rows
        $ui.Status.Text=if ($result.Changed) {"Aktualizováno $($result.Changed) balíčků. V Mod Installeru potvrď Instalovat."}
            elseif ($result.Pending) {"K aktualizaci zbývá $($result.Pending) balíčků."}
            else {"Všech $($result.Rows.Count) balíčků je aktuálních."}
        $ui.Detail.Text="GitHub  ·  $($result.Rev)  ·  $(Get-Date -Format 'HH:mm')    /    Změny do hry přenese tlačítko Instalovat."
    } catch {
        $ui.Status.Text=$_.Exception.Message
        $ui.Status.ToolTip=$ui.Status.Text
        $ui.Detail.Text='Aktualizace se nezdařila. Můžeš použít místní instalátor nebo obnovit seznam.'
        Show-Local
    } finally {
        $script:job.Dispose()
        Set-Working $false
    }
})
$ui.Auto.Add_Click({$ui.Apply.IsEnabled=$ui.Auto.IsChecked; Save-Preferences})
$ui.Apply.Add_Click({Save-Preferences})
$ui.Refresh.Add_Click({Start-Check 'Check'})
$ui.Update.Add_Click({Start-Check 'Apply'})
$ui.Github.Add_Click({Start-Process 'https://github.com/TheBeckeros/FC5-AV-Mods'})
$ui.Browse.Add_Click({
    $dlg=New-Object Microsoft.Win32.OpenFileDialog
    $dlg.Title='Vyber FC5ModInstaller.exe'
    $dlg.Filter='Far Cry 5 Mod Installer|FC5ModInstaller.exe'
    if ($dlg.ShowDialog($w)) {
        $ui.Path.Text=$ui.Path.ToolTip=Split-Path $dlg.FileName
        Save-Preferences
        Show-Local
        Start-Check 'Check'
    }
})
$ui.Launch.Add_Click({
    $exe=Join-Path $ui.Path.Text 'FC5ModInstaller.exe'
    if (!(Test-Path -LiteralPath $exe -PathType Leaf)) { $ui.Status.Text='Klikni na Aktualizovat nyní nebo vyber existující instalátor.';return }
    if (Get-Process FarCry5,FC5ModInstaller,FCModInstaller,DuniaModInstaller -ErrorAction SilentlyContinue) { $ui.Status.Text='Hra nebo Mod Installer už běží.';return }
    try { Start-Process -FilePath $exe -WorkingDirectory $ui.Path.Text; $w.Close() }
    catch { $ui.Status.Text=$_.Exception.Message }
})
$w.Add_Closing({param($sender,$eventArgs)
    if ($timer.IsEnabled) { $eventArgs.Cancel=$true; $ui.Detail.Text='Počkej na dokončení kontroly nebo zápisu balíčků.' }
})
Show-Local
if ($Preview) {
    if ($TestUI) {
        Start-Check 'Check'
        while ($timer.IsEnabled) { $w.Dispatcher.Invoke([action]{},[Windows.Threading.DispatcherPriority]::Background); Start-Sleep -Milliseconds 50 }
        Write-Output $ui.Status.Text
    }
    $w.Content.Background=$w.Background
    $w.Content.Measure([Windows.Size]::new(800,690))
    $w.Content.Arrange([Windows.Rect]::new(0,0,800,690))
    $w.Content.UpdateLayout()
    $img=[Windows.Media.Imaging.RenderTargetBitmap]::new(800,690,96,96,[Windows.Media.PixelFormats]::Pbgra32)
    $img.Render($w.Content)
    $enc=New-Object Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($img))
    $f=[IO.File]::Create($Preview)
    try {$enc.Save($f)} finally {$f.Close()}
    return
}
$lock=New-Object Threading.Mutex($false,'Local\AVFC5Loader')
try { $held=$lock.WaitOne(0) } catch [Threading.AbandonedMutexException] { $held=$true }
if (!$held) { [void][Windows.MessageBox]::Show('AV Mods už běží.');return }
try {
    $w.Add_ContentRendered({
        if ($ui.Auto.IsChecked) {
            if ($ui.Apply.IsChecked) {Start-Check 'Apply'} else {Start-Check 'Check'}
        }
    })
    [void]$w.ShowDialog()
} finally { $lock.ReleaseMutex(); $lock.Dispose() }
