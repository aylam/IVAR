package fit.ivar.tracker;
import android.app.*;
import android.content.res.AssetFileDescriptor;
import android.media.*;
import android.os.*;
import android.view.*;
import android.widget.*;
import android.graphics.*;
import android.graphics.drawable.GradientDrawable;
import java.io.*;
public final class Clip extends Activity implements SurfaceHolder.Callback {
 MediaPlayer player;
 SurfaceView video;
 Control toggle;
 SeekBar seek;
 TextView clock;
 boolean dragging;
 final Runnable update=new Runnable(){
  public void run(){
   if(!ready||!active)return;
   int time=getCurrentPosition();
   if(!dragging)seek.setProgress(time);
   clock.setText(stamp(time)+" / "+stamp(getDuration()));
   seek.postDelayed(this,300);
  }
 };
 String stamp(int ms){return String.format(java.util.Locale.ROOT,"%d:%02d",ms/60000,ms/1000%60);}
 final class Control extends View {
  final boolean close;
  final Paint p=new Paint(Paint.ANTI_ALIAS_FLAG);
  Control(boolean close){
   super(Clip.this);this.close=close;setFocusable(true);setClickable(true);
   setContentDescription(close?"Close video":"Pause");
   setOnClickListener(v->{if(close){finish();return;}if(!ready)return;
    if(player.isPlaying()){player.pause();playing=false;}else{player.start();playing=true;}
    setContentDescription(playing?"Pause":"Play");invalidate();});
  }
  protected void drawableStateChanged(){super.drawableStateChanged();invalidate();}
  protected void onDraw(Canvas c){
   float x=getWidth()/2f,y=getHeight()/2f;
   c.translate(x,y);c.scale(getResources().getDisplayMetrics().density,getResources().getDisplayMetrics().density);
   p.setStyle(Paint.Style.FILL);p.setColor(isPressed()?0xff999999:close?0xff303033:0xfffafafa);
   c.drawCircle(0,0,20,p);p.setColor(close?Color.WHITE:0xff101012);
   if(close){
    p.setStrokeCap(Paint.Cap.ROUND);p.setStrokeWidth(2);c.drawLine(-6,-6,6,6,p);c.drawLine(-6,6,6,-6,p);
   }else if(playing){c.drawRoundRect(-6,-7,-2,7,1,1,p);c.drawRoundRect(2,-7,6,7,1,1,p);}
   else{Path t=new Path();t.moveTo(-5,-8);t.lineTo(8,0);t.lineTo(-5,8);t.close();p.setStyle(Paint.Style.FILL_AND_STROKE);p.setStrokeWidth(1.6f);p.setStrokeJoin(Paint.Join.ROUND);c.drawPath(t,p);}
  }
 }
 boolean ready,playing=true,active;
 int position=0;
 String slug;
 int dp(int n){return Math.round(getResources().getDisplayMetrics().density*n);}
 public void onCreate(Bundle saved){
  super.onCreate(saved);
  slug=getIntent().getData()==null?null:getIntent().getData().getLastPathSegment();
  if(slug==null||!slug.matches("[a-z0-9-]{1,120}")){finish();return;}
  if(saved!=null){position=saved.getInt("time");playing=saved.getBoolean("play");}
  FrameLayout root=new FrameLayout(this);
  root.setBackgroundColor(Color.argb(210,0,0,0));
  LinearLayout card=new LinearLayout(this);card.setOrientation(LinearLayout.VERTICAL);
  GradientDrawable bg=new GradientDrawable();bg.setColor(0xff171719);bg.setCornerRadius(dp(22));
  card.setBackground(bg);card.setClipToOutline(true);card.setClickable(true);
  LinearLayout top=new LinearLayout(this);top.setGravity(Gravity.CENTER_VERTICAL);top.setPadding(dp(16),0,dp(6),0);
  TextView name=new TextView(this);name.setText(slug.replace('-',' '));name.setAllCaps(true);name.setTextSize(12);name.setTypeface(Typeface.DEFAULT_BOLD);name.setTextColor(0xffededed);
  name.setSingleLine(true);name.setEllipsize(android.text.TextUtils.TruncateAt.END);
  top.addView(name,new LinearLayout.LayoutParams(0,-2,1));top.addView(new Control(true),dp(48),dp(48));
  card.addView(top,new LinearLayout.LayoutParams(-1,dp(58)));
  FrameLayout frame=new FrameLayout(this);
  frame.setBackgroundColor(Color.BLACK);
  video=new SurfaceView(this);
  frame.addView(video,new FrameLayout.LayoutParams(-1,-1,Gravity.CENTER));
  card.addView(frame,new LinearLayout.LayoutParams(-1,dp(240)));
  LinearLayout bottom=new LinearLayout(this);bottom.setGravity(Gravity.CENTER_VERTICAL);bottom.setPadding(dp(6),0,dp(14),0);
  toggle=new Control(false);toggle.setContentDescription(playing?"Pause":"Play");
  bottom.addView(toggle,dp(48),dp(48));
  seek=new SeekBar(this);seek.setContentDescription("Video position");
  seek.setProgressTintList(android.content.res.ColorStateList.valueOf(Color.WHITE));
  seek.setThumbTintList(android.content.res.ColorStateList.valueOf(Color.WHITE));
  seek.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener(){
   public void onProgressChanged(SeekBar bar,int value,boolean user){if(user&&ready&&!dragging)player.seekTo(value);}
   public void onStartTrackingTouch(SeekBar bar){dragging=true;}
   public void onStopTrackingTouch(SeekBar bar){dragging=false;if(ready)player.seekTo(bar.getProgress());}
  });
  bottom.addView(seek,new LinearLayout.LayoutParams(0,dp(48),1));
  clock=new TextView(this);clock.setTextColor(Color.WHITE);clock.setTextSize(12);clock.setText("0:00 / 0:00");
  bottom.addView(clock);card.addView(bottom,-1,dp(60));
  FrameLayout.LayoutParams params=new FrameLayout.LayoutParams(-1,-2,Gravity.CENTER);params.setMargins(dp(12),0,dp(12),0);
  root.addView(card,params);root.setOnClickListener(v->finish());
  setContentView(root);
  frame.setOnClickListener(v->toggle.performClick());
  video.getHolder().addCallback(this);
 }
 public void surfaceCreated(SurfaceHolder h){
  try(AssetFileDescriptor fd=getAssets().openFd("flutter_assets/ivar/"+slug+".mp4")){
   player=new MediaPlayer();
   player.setDisplay(h);player.setDataSource(fd.getFileDescriptor(),fd.getStartOffset(),fd.getLength());
   player.setLooping(true);
   player.setOnErrorListener((m,w,e)->{failed();return true;});
   player.setOnPreparedListener(m->{
    if(m!=player)return;
    ready=true;
    int w=Math.max(1,m.getVideoWidth()),ht=Math.max(1,m.getVideoHeight());
    float scale=Math.min((float)getWindow().getDecorView().getWidth()/w-dp(24)/(float)w,Math.max(1,getWindow().getDecorView().getHeight()-dp(188))/(float)ht);
    View parent=(View)video.getParent();
    parent.getLayoutParams().height=(int)(ht*scale);parent.requestLayout();
    video.setLayoutParams(new FrameLayout.LayoutParams((int)(w*scale),(int)(ht*scale),Gravity.CENTER));
    if(position>0)m.seekTo(position);
    if(active&&playing)m.start();seek.setMax(m.getDuration());update.run();
   });
   player.prepareAsync();
  }catch(Exception e){failed();}
 }
 void failed(){Toast.makeText(this,"This video could not be opened on this device",Toast.LENGTH_LONG).show();finish();}
 public void surfaceChanged(SurfaceHolder h,int f,int w,int t){}
 public void surfaceDestroyed(SurfaceHolder h){release();}
 void release(){seek.removeCallbacks(update);if(player!=null){if(ready)position=getCurrentPosition();ready=false;player.release();player=null;}}
 protected void onDestroy(){if(seek!=null)release();super.onDestroy();}
 protected void onResume(){super.onResume();active=true;if(ready&&playing)player.start();update.run();}
 protected void onPause(){active=false;if(seek!=null)seek.removeCallbacks(update);if(ready)player.pause();super.onPause();}
 protected void onSaveInstanceState(Bundle b){b.putInt("time",ready?getCurrentPosition():position);b.putBoolean("play",playing);super.onSaveInstanceState(b);}
 public int getDuration(){return ready?player.getDuration():0;}
 public int getCurrentPosition(){return ready?player.getCurrentPosition():0;}
}
