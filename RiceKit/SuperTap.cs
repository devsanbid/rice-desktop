using System;
using System.Runtime.InteropServices;
using System.Windows.Forms;
class SuperTap {
 [UnmanagedFunctionPointer(CallingConvention.Winapi)] delegate IntPtr Proc(IntPtr h,uint msg,IntPtr w,IntPtr l);
 [StructLayout(LayoutKind.Sequential,CharSet=CharSet.Unicode)]
 struct WClass {public uint style;public Proc handler;public int extra,windowExtra;public IntPtr instance,icon,cursor,background;public string menu,name;}
 [DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern ushort RegisterClass(ref WClass wc);
 [DllImport("kernel32.dll",CharSet=CharSet.Unicode)]static extern IntPtr GetModuleHandle(string name);
 [DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern IntPtr CreateWindowEx(int ex,string cls,string name,int style,int x,int y,int w,int h,IntPtr parent,IntPtr menu,IntPtr module,IntPtr data);
 [DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern IntPtr DefWindowProc(IntPtr h,uint msg,IntPtr w,IntPtr l);
 [DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern IntPtr FindWindowEx(IntPtr p,IntPtr a,string cls,string name);
 static readonly Proc handler=DefWindowProc;
 static int Main(string[] args){
 const string cls="WincastMessageWindow", name="Wincast";
 IntPtr parent=new IntPtr(-3),zero=IntPtr.Zero;
 var existing=FindWindowEx(parent,zero,cls,name);
 if(args.Length>0)return existing==zero?1:0;
 if(existing!=zero)return 0;
 var wc=new WClass{handler=handler,name=cls,instance=GetModuleHandle(null)};
 if(RegisterClass(ref wc)==0)return 2;
 if(CreateWindowEx(0,cls,name,0,0,0,0,0,parent,zero,wc.instance,zero)==zero)return 3;
 Application.Run();return 0;
 }
}
