import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/lyrics/lyrics_cache_models.dart';
import 'package:vynody/widgets/vinyl/vinyl_inspector.dart';
void main(){
testWidgets('curl preview', (t) async {
  final key=GlobalKey();
  const dir='C:/Users/zgmf3/.codex/visualizations/2027/01/02/01a2d585-2499-7da2-9663-3d18cea14a5c';
  t.view.devicePixelRatio=1;
  t.view.physicalSize=const Size(390,844);
  addTearDown(t.view.reset);
  late final Uint8List art;
  await t.runAsync(()async{
    for (final (name,path) in [('Preview','msyh.ttc'),('Roboto','segoeui.ttf'),('Songti SC','simsun.ttc'),('SimSun','simsun.ttc'),('Georgia','georgia.ttf'),('MaterialIcons','D:/flutter/3.44.9/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')]){
      final f=File(path.contains(':')?path:'C:/Windows/Fonts/$path');
      await (FontLoader(name)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
    }
    art=File('build/book-curl/art.png').readAsBytesSync();
  });
  final lyrics=['暮色落在半岛的窗棂\n水鸟衔走最后一片云\n有艘小船沿着旧日的航线\n把远处的灯火带回港湾\n\n你穿过一条晒网的长街\n风吹起蓝布衫的一角\n我把想说的话写在车票背面\n折成一张小小的帆\n\n此刻天边的光还没有散\n就让我们在堤岸坐一会儿\n听一听潮声\n从石阶深处慢慢涨上来',
    '钟楼敲过第七下\n潮水开始漫过沙洲\n开往南方的末班渡轮\n摇着一船橘色的晚霞\n\n等到白色的浪花隐去\n再和我说说你的岛屿\n那条窄窄的路通向哪里\n沿途可还有人种着木棉\n\n夜风把桅杆吹成了弦\n我们坐在甲板的另一边\n一盏灯亮起，一盏灯熄灭\n海面上留下细细的银线',
    '退潮后留下的浅水湾\n把整座天空分成小片\n你蹲下身去看一只小蟹\n它忙着搬运自己的夏天\n\n每一处石缝都藏着回声\n每一阵浪都有岸边的名字\n当水线重新铺过脚背\n我们又长大了一点'];
  final names=['岸边来信','第七声钟','潮间带','小岛夜航','信号灯','明日清晨','白帆','浪里的星光','陪我看海','月升时分','日落大道','潮汐'];
  await t.pumpWidget(RepaintBoundary(key:key,child:MaterialApp(
    debugShowCheckedModeBanner:false,theme:ThemeData(fontFamily:'Preview'),
    localizationsDelegates:AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,locale:const Locale('zh'),
    home:Scaffold(body:Center(child:VinylCover(title:'落日航线',artist:'南湾回声',year:'2026',
      artwork:Image.memory(art,width:600,height:600,fit:BoxFit.cover),
      tracks:[for(final n in names)MusicFile(name:n,path:n,title:n,durationMillis:180000)],
      readLyrics:(keys)async=>{for(final(i,k) in keys.indexed) k:LyricsCacheRecord(cacheKey:k,source:LyricsCacheSource.external,isSynced:false,syncedLyrics:lyrics[i%3],syncedLines:const [],timelineOffsetMillis:0,updatedAtMillis:0)},
      child:const SizedBox.square(dimension:180)))))));
  Future<void> tap(Finder f)async{await t.tap(f);await t.pumpAndSettle();}
  Finder by(String k)=>find.byKey(ValueKey(k));
  int n=0;
  Directory('build/book-curl').createSync(recursive:true);
  Future<void> shot(int count)async{
    for(int i=0;i<count;i++){
    await t.pump(const Duration(milliseconds: 40));
    if(n<193){n++;continue;}
    await t.runAsync(()async{
      final img=await (key.currentContext!.findRenderObject() as RenderRepaintBoundary).toImage(pixelRatio:1.5);
      File('build/book-curl/${n++}.png').writeAsBytesSync((await img.toByteData(format:ui.ImageByteFormat.png))!.buffer.asUint8List());img.dispose();
    });}
  }
  await t.pumpAndSettle();
  await tap(find.byType(VinylCover));
  await tap(by('vinyl-action'));await tap(by('vinyl-action'));
  await tap(by('vinyl-booklet'));await tap(by('booklet-open'));
  await shot(10);
  Future<void> drag(Offset start, Offset delta,int count)async{
    final d=await t.startGesture(start);
    for(int i=0;i<count;i++){await d.moveBy(delta);await shot(1);}
    await shot(4);
    await d.up();await t.pump();await shot(21);
  }
  await drag(const Offset(350,617),const Offset(-9,-3),10);
  await drag(const Offset(350,617),const Offset(-12,-2),18);
  await drag(const Offset(348,190),const Offset(-11,2),17);
  await drag(const Offset(30,601),const Offset(13,-2),17);
  await t.tap(by('booklet-prev'));await t.pump();await shot(21);
  await t.tapAt(const Offset(220,108));await t.pump();await shot(22);
  expect(by('booklet-paper'),findsNothing);
  expect(by('vinyl-booklet'),findsOneWidget);
});
}
