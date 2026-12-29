param([switch]$Undo)
$ErrorActionPreference='Stop'
$key=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey('SYSTEM\CurrentControlSet\Control\Keyboard Layout',$true)
if(!$key){throw 'Administrator approval is required for the Caps Lock mapping.'}
try {
 $old=[byte[]]$key.GetValue('Scancode Map')
 if(!$old){$old=[byte[]]@(0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0)}
 if($old.Length -lt 16 -or $old.Length -ne 12+4*[BitConverter]::ToUInt32($old,8)){throw 'Unexpected scancode map. Existing mapping preserved.'}
 for($i=12;$i -lt $old.Length-4;$i+=4){
  if([BitConverter]::ToUInt16($old,$i+2) -eq 58){
   if([BitConverter]::ToUInt16($old,$i) -ne 1){throw 'Caps Lock is already mapped to another key.'}
   if(!$Undo){exit 10}
   if($old.Length -eq 20){$key.DeleteValue('Scancode Map')}
   else{
    $new=[byte[]]($old[0..($i-1)]+$old[($i+4)..($old.Length-1)])
    [BitConverter]::GetBytes([int](($new.Length-12)/4)).CopyTo($new,8)
    $key.SetValue('Scancode Map',$new,'Binary')
   }
   exit 0
  }
 }
 if(!$Undo){
  $new=[byte[]]($old[0..($old.Length-5)]+@(1,0,58,0,0,0,0,0))
  [BitConverter]::GetBytes([int](($new.Length-12)/4)).CopyTo($new,8)
  $key.SetValue('Scancode Map',$new,'Binary')
 }
}finally{$key.Close()}
