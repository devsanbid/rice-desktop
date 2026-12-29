using System;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Diagnostics;
using System.Windows.Forms;
[assembly: AssemblyTitle("Rice Desktop Setup")]
[assembly: AssemblyDescription("Personal Windows 11 desktop installer")]
[assembly: AssemblyVersion("1.1.0.0")]
class RiceDesktopSetup {
 static int Main(string[] args) {
  bool check=args.Length==1 && args[0]=="--check", extract=args.Length==1 && args[0]=="--extract";
  if(args.Length>0 && !check && !extract) return 2;
  var path=Path.Combine(Path.GetTempPath(),"RiceKit-"+Guid.NewGuid().ToString("N"));
  int code=1;
  try {
   if(extract)path=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile),"RiceKit-Source-"+Guid.NewGuid().ToString("N").Substring(0,8));
   Console.Title="Rice Desktop | Windows 11";
   Console.WriteLine("Rice Desktop    /    "+(check?"Package test":extract?"Extract files":"Setup"));
   if(!check && !extract)Console.WriteLine("Save open work. Desktop apps may restart. Internet required. Caps Lock remap requests administrator approval.");
   Directory.CreateDirectory(path);
   using(var stream=Assembly.GetExecutingAssembly().GetManifestResourceStream("Kit.zip"))
   using(var zip=new ZipArchive(stream,ZipArchiveMode.Read))zip.ExtractToDirectory(path);
   if(extract){Console.WriteLine(path);return 0;}
   var p=new ProcessStartInfo(Path.Combine(Environment.SystemDirectory,@"WindowsPowerShell\v1.0\powershell.exe"),
    "-NoLogo -NoProfile -ExecutionPolicy Bypass -File \""+Path.Combine(path,"Install.ps1")+"\""+(check?" -Check":""));
   p.WorkingDirectory=path;p.UseShellExecute=false;
   using(var ps=Process.Start(p)){ps.WaitForExit();code=ps.ExitCode;}
  }catch(Exception e){Console.Error.WriteLine(e.Message);code=1;}
  finally{
   if(!extract && Directory.Exists(path)){try{Directory.Delete(path,true);}catch(Exception e){Console.WriteLine("Temporary folder: "+path+" "+e.Message);}}
  }
  if(!check){
   if(code!=0)Console.WriteLine("Setup did not finish. See the message above.");
   Console.WriteLine("Press Enter to close.");Console.ReadLine();
  }
  return code;
 }
}
