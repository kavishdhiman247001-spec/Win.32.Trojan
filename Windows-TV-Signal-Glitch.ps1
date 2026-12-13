# Windows TV Signal Glitch Effect
# Safe visual simulation: does not alter the desktop, registry, or system files.
# Press ESC to close the effect.

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$source = @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Windows.Forms;

public class SignalGlitchForm : Form
{
    private Bitmap desktop;
    private Timer timer;
    private Random random = new Random();
    private int frame = 0;

    public SignalGlitchForm()
    {
        Rectangle bounds = Screen.PrimaryScreen.Bounds;
        this.Bounds = bounds;
        this.FormBorderStyle = FormBorderStyle.None;
        this.StartPosition = FormStartPosition.Manual;
        this.TopMost = true;
        this.ShowInTaskbar = false;
        this.KeyPreview = true;
        this.DoubleBuffered = true;
        this.BackColor = Color.Black;

        // Capture the desktop before covering it.
        desktop = new Bitmap(bounds.Width, bounds.Height);
        using (Graphics g = Graphics.FromImage(desktop))
            g.CopyFromScreen(bounds.Location, Point.Empty, bounds.Size);

        timer = new Timer();
        timer.Interval = 45;
        timer.Tick += delegate { frame++; this.Invalidate(); };
        timer.Start();

        this.KeyDown += delegate(object sender, KeyEventArgs e) {
            if (e.KeyCode == Keys.Escape) this.Close();
        };
        this.FormClosed += delegate {
            timer.Stop();
            timer.Dispose();
            if (desktop != null) desktop.Dispose();
        };
    }

    protected override void OnPaint(PaintEventArgs e)
    {
        Graphics g = e.Graphics;
        int w = this.ClientSize.Width;
        int h = this.ClientSize.Height;

        g.Clear(Color.Black);
        g.InterpolationMode = InterpolationMode.NearestNeighbor;
        g.DrawImage(desktop, new Rectangle(0, 0, w, h));

        // Moving horizontal image slices.
        int sliceCount = 5 + random.Next(10);
        for (int i = 0; i < sliceCount; i++)
        {
            int y = random.Next(h);
            int sh = random.Next(3, Math.Max(4, h / 22));
            int shift = random.Next(-75, 76);
            Rectangle src = new Rectangle(0, y, w, Math.Min(sh, h - y));
            Rectangle dst = new Rectangle(shift, y, w, src.Height);
            g.DrawImage(desktop, dst, src, GraphicsUnit.Pixel);
        }

        // Colored horizontal interference bands.
        Color[] colors = {
            Color.FromArgb(180, 255, 0, 70),
            Color.FromArgb(170, 0, 220, 255),
            Color.FromArgb(170, 40, 255, 90),
            Color.FromArgb(180, 190, 60, 255),
            Color.FromArgb(160, 255, 220, 30)
        };

        for (int i = 0; i < 65; i++)
        {
            int y = random.Next(h);
            int bandHeight = random.Next(1, 5);
            using (Brush b = new SolidBrush(colors[random.Next(colors.Length)]))
                g.FillRectangle(b, 0, y, w, bandHeight);
        }

        // Fine scanlines.
        using (Brush scan = new SolidBrush(Color.FromArgb(65, 0, 0, 0)))
        {
            for (int y = 0; y < h; y += 4)
                g.FillRectangle(scan, 0, y, w, 1);
        }

        // Occasional bright horizontal tracking bar.
        if (frame % 3 == 0)
        {
            int y = random.Next(h);
            using (Brush b = new SolidBrush(Color.FromArgb(75, 230, 245, 255)))
                g.FillRectangle(b, 0, y, w, random.Next(5, 24));
        }
    }
}
'@

Add-Type -TypeDefinition $source -ReferencedAssemblies System.Windows.Forms,System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
[System.Windows.Forms.Application]::Run([SignalGlitchForm]::new())
