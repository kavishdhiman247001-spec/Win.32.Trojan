# Create 50 random calculator windows to fill the screen
for ($i = 0; $i -lt 50; $i++) {
    Start-Process calc.exe -WindowStyle Maximized
    # Randomly move and resize each window
    $hwnd = (Get-Process | Where-Object {$_.MainWindowTitle -eq "Calculator"}).MainWindowHandle
    if ($hwnd) {
        Add-Type @"
            using System;
            using System.Runtime.InteropServices;
            public class Win32 {
                [DllImport("user32.dll")]
                public static extern bool MoveWindow(IntPtr hWnd, int X, int Y, int nWidth, int nHeight, bool bRepaint);
            }
"@
        $x = Get-Random -Minimum 0 -Maximum 1920
        $y = Get-Random -Minimum 0 -Minimum 1080
        $w = Get-Random -Minimum 100 -Maximum 400
        $h = Get-Random -Minimum 100 -Maximum 400
        [Win32]::MoveWindow($hwnd, $x, $y, $w, $h, $true)
    }
}
# Keep the script running so windows stay open
while ($true) { Start-Sleep -Seconds 1 }