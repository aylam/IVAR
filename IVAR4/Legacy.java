package fit.ivar.tracker;
import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.webkit.*;
import java.io.*;
import java.nio.charset.StandardCharsets;
import org.json.*;

public final class Legacy extends Activity {
 private WebView view;
 private boolean started;
 private void launch(){
  if(started || isFinishing())return;
  started=true;
  if(view!=null){view.destroy();view=null;}
  startActivity(new Intent().setClassName(this,"com.gymmane.app.MainActivity")
    .setAction(Intent.ACTION_MAIN).addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP|Intent.FLAG_ACTIVITY_SINGLE_TOP));
  finish();
 }
 @Override public void onCreate(Bundle b){
  super.onCreate(b);
  File file=new File(getFilesDir(),"legacy-ivar.json");
  if(file.exists()){launch();return;}
  try{
   view=new WebView(this);
   view.getSettings().setJavaScriptEnabled(true);
   view.getSettings().setDomStorageEnabled(true);
   view.getSettings().setBlockNetworkLoads(true);
   view.setWebViewClient(new WebViewClient(){
    @Override public void onPageFinished(WebView w,String url){
     if(started)return;
     w.evaluateJavascript("(function(){var o={};for(var i=0;i<localStorage.length;i++){var k=localStorage.key(i);try{o[k]=JSON.parse(localStorage.getItem(k))}catch(e){}}return o})()",v->{
      if(started)return;
      try{
       JSONObject data=new JSONObject(v);
       File tmp=new File(getFilesDir(),"legacy.tmp");
       try(FileOutputStream out=new FileOutputStream(tmp)){out.write(data.toString().getBytes(StandardCharsets.UTF_8));}
       tmp.renameTo(file);
      }catch(Exception ignored){}
      launch();
     });
    }
   });
   view.loadUrl("file:///android_asset/index.html");
   getWindow().getDecorView().postDelayed(this::launch,4500);
  }catch(Exception e){launch();}
 }
}
