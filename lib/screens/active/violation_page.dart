part of '../../widgets/main.dart';

const _violationCategories = {'bolos':'Bolos', 'terlambat':'Terlambat', 'seragam':'Seragam', 'tata_tertib':'Tata tertib', 'lainnya':'Lainnya'};
const _violationStatuses = {'proses':'Proses', 'selesai':'Selesai', 'batal':'Dibatalkan'};

List<_AttendanceDoc> _violationSorted(List<_AttendanceDoc> docs) => [...docs]..sort((a,b) {
  final result = _recordDay(b.data()).compareTo(_recordDay(a.data()));
  return result == 0 ? (b.data()['createdAt'] as Timestamp).compareTo(a.data()['createdAt'] as Timestamp) : result;
});
Query<Map<String,dynamic>> _violationQuery({String? studentUid, String? classId}) {
  final records = FirebaseFirestore.instance.collection('violations');
  if (studentUid != null) return records.where('studentUid', isEqualTo: studentUid);
  if (classId != null && classId.isNotEmpty) return records.where('classId', isEqualTo: classId);
  return records;
}

class _ViolationScoreLine extends StatelessWidget {
  const _ViolationScoreLine({required this.uid});
  final String uid;
  @override
  Widget build(BuildContext context) => _AttendanceQuery(query: _violationQuery(studentUid: uid), builder: (docs) {
    final score = DisciplineScore(docs.map((d) => d.data()));
    return Text('Skor kedisiplinan: ${score.score}/100', style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.w800));
  });
}
class _ViolationStats extends StatelessWidget {
  const _ViolationStats({required this.docs});
  final List<_AttendanceDoc> docs;
  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 6, children: [
    Chip(label: Text('Total laporan: ${docs.length}')),
    for (final s in _violationStatuses.entries) Chip(label: Text('${s.value}: ${docs.where((d) => d.data()['status'] == s.key).length}')),
  ]);
}
class _ViolationCard extends StatelessWidget {
  const _ViolationCard({required this.record, this.onEdit, this.showReporter = false});
  final bool showReporter;
  final _AttendanceDoc record;
  final VoidCallback? onEdit;
  @override
  Widget build(BuildContext context) {
    final d = record.data();
    return Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Expanded(child: Text('${_violationCategories[d['category']]} · ${d['studentName']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))), Chip(label: Text(_violationStatuses[d['status']] ?? 'Tidak diketahui'))]),
      Text('${d['className']} · ${_attendanceDate(_recordDay(d))}'),
      const SizedBox(height: 6), Text('Poin: ${d['points']} · ${d['status'] == 'selesai' ? 'Diperhitungkan' : 'Belum/tidak diperhitungkan'}'),
      const SizedBox(height: 6), Text('${d['description']}'),
      if (showReporter) _AttendanceDocument(ref: FirebaseFirestore.instance.collection('users').doc(d['createdBy'] as String), builder: (data) => Text('Pelapor: ${data?['name'] ?? 'Tidak tersedia'}')),
      if (showReporter) _AttendanceDocument(ref: FirebaseFirestore.instance.collection('users').doc(d['updatedBy'] as String), builder: (data) => Text('Pembaruan terakhir oleh: ${data?['name'] ?? 'Tidak tersedia'}')),
      if (onEdit != null) OutlinedButton.icon(onPressed: onEdit, icon: const Icon(Icons.edit_outlined), label: const Text('Koreksi / ubah status')),
    ])));
  }
}
class _ViolationList extends StatefulWidget {
  const _ViolationList({required this.docs, this.showReporter = false});
  final bool showReporter;
  final List<_AttendanceDoc> docs;
  @override
  State<_ViolationList> createState() => _ViolationListState();
}
class _ViolationListState extends State<_ViolationList> {
  String search = '', status = '', category = '';
  @override
  Widget build(BuildContext context) {
    final rows = _violationSorted(widget.docs).where((r) {
      final d = r.data();
      return (status.isEmpty || d['status'] == status) && (category.isEmpty || d['category'] == category) &&
        '${d['studentName']} ${d['className']} ${_attendanceDate(_recordDay(d))} ${_violationCategories[d['category']]} ${d['description']}'.toLowerCase().contains(search);
    }).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _ViolationStats(docs: widget.docs),
      TextField(onChanged: (v) => setState(() => search = v.trim().toLowerCase()), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'Cari nama, kelas, tanggal (DD/MM/YYYY), kronologi')),
      const SizedBox(height: 8),
      Wrap(spacing: 6, runSpacing: 4, children: [for (final e in {'':'Semua status', ..._violationStatuses}.entries) ChoiceChip(label: Text(e.value), selected: status == e.key, onSelected: (_) => setState(() => status = e.key))]),
      DropdownButtonFormField<String>(initialValue: category, isExpanded: true, decoration: const InputDecoration(labelText: 'Jenis pelanggaran'), items: [for(final e in {'':'Semua jenis', ..._violationCategories}.entries) DropdownMenuItem(value:e.key,child:Text(e.value))], onChanged: (v) => setState(() => category = v ?? '')),
      if (rows.isEmpty) const _AttendanceNotice('Tidak ada laporan yang sesuai.'),
      for (final r in rows) _ViolationCard(record:r, showReporter: widget.showReporter),
    ]);
  }
}
class _ViolationRecent extends StatefulWidget {
  const _ViolationRecent({required this.classId});
  final String classId;
  @override
  State<_ViolationRecent> createState() => _ViolationRecentState();
}
class _ViolationRecentState extends State<_ViolationRecent> {
  bool showAll = false;
  @override
  void didUpdateWidget(covariant _ViolationRecent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.classId != widget.classId) showAll = false;
  }
  @override
  Widget build(BuildContext context) => _AttendanceQuery(query: _violationQuery(classId: widget.classId), builder: (docs) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const SizedBox(height: 12),
    Row(children: [const Expanded(child: Text('Pelanggaran Terbaru', style: TextStyle(fontWeight: FontWeight.w900, fontSize:18))), TextButton(onPressed: () => setState(() => showAll = !showAll), child: Text(showAll ? 'Ringkas' : 'Lihat Semua'))]),
    if (showAll) _ViolationList(docs: docs) else ...[
      _ViolationStats(docs: docs),
      if (docs.isEmpty) const _AttendanceNotice('Belum ada pelanggaran dilaporkan.'),
      for (final d in _violationSorted(docs).take(3)) _ViolationCard(record: d),
    ],
  ]));
}
class _ViolationPersonReports extends StatelessWidget {
  const _ViolationPersonReports({required this.uid});
  final String uid;
  @override
  Widget build(BuildContext context) => _AttendanceQuery(query: _violationQuery(studentUid: uid), builder: (docs) {
    final score = DisciplineScore(docs.map((d) => d.data()));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(padding: const EdgeInsets.all(14), decoration: DisciplineSurfaces.card(radius:20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Skor kedisiplinan', style: TextStyle(fontWeight: FontWeight.w800)),
        Text('${score.score}/100', style: const TextStyle(color: AppColors.green, fontSize: 24, fontWeight: FontWeight.w900)),
        LinearProgressIndicator(value: score.score / 100),
        Text('Total poin selesai: ${score.completedPoints}'),
        _ViolationStats(docs:docs),
      ])),
      const SizedBox(height:8),
      const Text('Riwayat pelanggaran', style: TextStyle(fontWeight: FontWeight.w800, fontSize:16)),
      if (docs.isEmpty) const _AttendanceNotice('Belum ada pelanggaran.'),
      for (final d in _violationSorted(docs)) _ViolationCard(record:d),
    ]);
  });
}

class SchoolViolationPage extends StatelessWidget {
  const SchoolViolationPage({super.key, required this.role, required this.username});
  final String role, username;
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Center(child: Text('Sesi berakhir. Login kembali.'));
    final db = FirebaseFirestore.instance;
    return SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      AppHeader(title: role == 'Guru' ? 'Laporan Pelanggaran & Bolos' : 'Riwayat Pelanggaran', subtitle: '$username · Firebase'),
      const SizedBox(height: 12),
      if (role == 'Admin') _AttendanceQuery(query: _violationQuery(), builder: (docs) => _ViolationList(docs:docs, showReporter: true))
      else if (role == 'Guru') _AttendanceQuery(query: db.collection('classes').where('homeroomTeacherUid', isEqualTo: uid), builder: (home) =>
        _AttendanceQuery(query: db.collection('class_teacher_links').where('teacherUid', isEqualTo: uid), builder: (links) => _ViolationTeacherPicker(ids: <String>{...home.map((c)=>c.id), ...links.map((l)=>l.data()['classId']).whereType<String>()}.toList()..sort())))
      else if (role == 'Siswa') _ViolationPersonReports(uid:uid)
      else if (role == 'Orang Tua') _AttendanceQuery(query: db.collection('student_parent_links').where('parentUid', isEqualTo:uid), builder: (links) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children:[
        if (links.isEmpty) const _AttendanceNotice('Belum ada anak terhubung.'),
        for(final child in links.map((l)=>l.data()['studentUid']).whereType<String>().toSet()) _AttendanceDocument(key:ValueKey(child), ref:db.collection('users').doc(child), builder:(data) => data == null ? const _AttendanceNotice('Profil anak tidak tersedia.') : Column(crossAxisAlignment:CrossAxisAlignment.stretch, children:[Text('${data['name']}',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:18)), _ViolationPersonReports(uid:child)])),
      ])),
    ]));
  }
}
class _ViolationTeacherPicker extends StatefulWidget {
  const _ViolationTeacherPicker({required this.ids});
  final List<String> ids;
  @override
  State<_ViolationTeacherPicker> createState() => _ViolationTeacherPickerState();
}
class _ViolationTeacherPickerState extends State<_ViolationTeacherPicker> {
  String? selected;
  @override
  Widget build(BuildContext context) {
    if(widget.ids.isEmpty) return const _AttendanceNotice('Belum ada kelas ditugaskan.');
    final id = widget.ids.contains(selected) ? selected! : widget.ids.first;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      DropdownButtonFormField<String>(key:ValueKey('violation:$id:${widget.ids.join(',')}'),initialValue:id,isExpanded:true,decoration:const InputDecoration(labelText:'Pilih kelas'),items:[for(final c in widget.ids) DropdownMenuItem(value:c,child:_AttendanceClassName(key:ValueKey(c),id:c))],onChanged:(v)=>setState(()=>selected=v)),
      const SizedBox(height:12),
      _AttendanceDocument(key:ValueKey(id),ref:FirebaseFirestore.instance.collection('classes').doc(id),builder:(data)=> data == null ? const _AttendanceNotice('Kelas tidak tersedia.') : _ViolationTeacherRoster(key:ValueKey(id),classId:id,className:'${data['name']}')),
    ]);
  }
}
class _ViolationTeacherRoster extends StatefulWidget {
  const _ViolationTeacherRoster({super.key,required this.classId,required this.className});
  final String classId,className;
  @override
  State<_ViolationTeacherRoster> createState()=>_ViolationTeacherRosterState();
}
class _ViolationTeacherRosterState extends State<_ViolationTeacherRoster> {
  String search='';
  @override
  Widget build(BuildContext context) {
    final db=FirebaseFirestore.instance;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      _ViolationRecent(classId:widget.classId),
      const SizedBox(height:12),
      const Text('Data Siswa · buat atau koreksi laporan',style:TextStyle(fontWeight:FontWeight.w900,fontSize:18)),
      TextField(onChanged:(v)=>setState(()=>search=v.trim().toLowerCase()),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),labelText:'Cari siswa atau NIS')),
      _AttendanceQuery(query:db.collection('students').where('classId',isEqualTo:widget.classId),builder:(students)=>Column(children:[
        if(students.isEmpty) const _AttendanceNotice('Belum ada siswa.'),
        for(final student in students) _AttendanceDocument(key:ValueKey(student.id),ref:db.collection('users').doc(student.id),unavailable:const SizedBox.shrink(),builder:(account){
          if(account==null||account['role']!='siswa'||account['isActive']!=true) return const SizedBox.shrink();
          final name='${account['name']}'; final nis='${student.data()['nis'] ?? ''}';
          if(!'$name $nis'.toLowerCase().contains(search)) return const SizedBox.shrink();
          return _ViolationTeacherStudent(key:ValueKey(student.id),uid:student.id,name:name,nis:nis,classId:widget.classId,className:widget.className);
        }),
      ])),
    ]);
  }
}
class _ViolationTeacherStudent extends StatelessWidget {
  const _ViolationTeacherStudent({super.key,required this.uid,required this.name,required this.nis,required this.classId,required this.className});
  final String uid,name,nis,classId,className;
  void edit(BuildContext context, {_AttendanceDoc? record, String category='tata_tertib'}) {
    showDialog<void>(context:context,barrierDismissible:false,builder:(_)=>_ViolationEditor(uid:uid,name:name,classId:classId,className:className,record:record,initialCategory:category));
  }
  @override
  Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Text(name,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:17)),Text('NIS: ${nis.isEmpty ? 'Belum diisi' : nis} · $className'),
    _AttendanceQuery(query:_violationQuery(studentUid:uid),builder:(docs)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Text('Skor kedisiplinan: ${DisciplineScore(docs.map((d)=>d.data())).score}/100',style:const TextStyle(color:AppColors.green,fontWeight:FontWeight.w800)),
      _ViolationStats(docs:docs),
      Wrap(spacing:8,runSpacing:8,children:[FilledButton.icon(onPressed:()=>edit(context),icon:const Icon(Icons.add),label:const Text('Buat laporan')),OutlinedButton.icon(onPressed:()=>edit(context,category:'bolos'),icon:const Icon(Icons.warning_amber),label:const Text('Lapor bolos'))]),
      ExpansionTile(title:Text('Riwayat & koreksi (${docs.length})'),children:[for(final r in _violationSorted(docs)) _ViolationCard(record:r,onEdit:()=>edit(context,record:r))]),
    ])),
  ])));
}
class _ViolationEditor extends StatefulWidget {
  const _ViolationEditor({required this.uid,required this.name,required this.classId,required this.className,required this.record,required this.initialCategory});
  final String uid,name,classId,className,initialCategory;
  final _AttendanceDoc? record;
  @override
  State<_ViolationEditor> createState()=>_ViolationEditorState();
}
class _ViolationEditorState extends State<_ViolationEditor> {
  final form=GlobalKey<FormState>();
  late final TextEditingController description,points;
  late String category,status;
  late DateTime day;
  bool saving=false;
  String? error;
  @override
  void initState(){super.initState(); final d=widget.record?.data(); description=TextEditingController(text:'${d?['description'] ?? ''}'); points=TextEditingController(text:'${d?['points'] ?? ''}'); category='${d?['category'] ?? widget.initialCategory}'; status='${d?['status'] ?? 'proses'}'; day=d==null?_attendanceToday():_recordDay(d);}
  @override
  void dispose(){description.dispose();points.dispose();super.dispose();}
  Future<void> save() async {
    if(saving||!form.currentState!.validate())return;
    final actor=FirebaseAuth.instance.currentUser?.uid;
    if(actor==null){setState(()=>error='Sesi berakhir.');return;}
    final confirmed=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Konfirmasi laporan'),content:Text('${widget.name} · ${_violationCategories[category]} · ${points.text} poin · ${_violationStatuses[status]}. Hanya laporan Selesai mengurangi skor.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Batal')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Simpan'))]));
    if(!mounted||confirmed!=true||saving)return;
    setState((){saving=true;error=null;});
    final db=FirebaseFirestore.instance;
    final values=<String,dynamic>{'description':description.text.trim(),'points':int.parse(points.text.trim()),'status':status,'updatedBy':actor,'updatedAt':FieldValue.serverTimestamp()};
    try{
      if(widget.record==null){
        await db.collection('violations').doc('${widget.uid}~${_attendanceDayKey(day)}~$category').set({...values,'studentUid':widget.uid,'studentName':widget.name,'classId':widget.classId,'className':widget.className,'day':Timestamp.fromDate(day),'category':category,'createdBy':actor,'createdAt':FieldValue.serverTimestamp()});
      }else{
        final record=widget.record!;
        await db.runTransaction<void>((tx)async{final current=await tx.get(record.reference); if(current.data()?['updatedAt']!=record.data()['updatedAt'])throw StateError('Laporan berubah.'); tx.update(record.reference,values);});
      }
      if(mounted)Navigator.pop(context);
    }on FirebaseException catch(e){if(mounted)setState(()=>error='Gagal (${e.code}). Periksa hak akses atau laporan kategori/tanggal yang sudah ada.');}
    catch(_){if(mounted)setState(()=>error='Laporan berubah. Tutup dan buka kembali laporan.');}
    finally{if(mounted)setState(()=>saving=false);}
  }
  @override
  Widget build(BuildContext context)=>PopScope(canPop:!saving,child:AlertDialog(title:Text(widget.record==null?'Buat laporan':'Koreksi laporan'),content:SizedBox(width:440,child:SingleChildScrollView(child:Form(key:form,child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Text(widget.name,style:const TextStyle(fontWeight:FontWeight.w800)),
    DropdownButtonFormField<String>(initialValue:category,isExpanded:true,decoration:const InputDecoration(labelText:'Jenis pelanggaran'),items:[for(final e in _violationCategories.entries)DropdownMenuItem(value:e.key,child:Text(e.value))],onChanged:saving||widget.record!=null?null:(v)=>setState(()=>category=v!)),
    OutlinedButton.icon(onPressed:saving||widget.record!=null?null:()async{final today=_attendanceToday();final picked=await showDatePicker(context:context,initialDate:DateTime(day.year,day.month,day.day),firstDate:DateTime(2000),lastDate:DateTime(today.year,today.month,today.day));if(mounted&&picked!=null)setState(()=>day=DateTime.utc(picked.year,picked.month,picked.day));},icon:const Icon(Icons.calendar_today),label:Text('${_attendanceDate(day)} (WIB)')),
    TextFormField(controller:description,enabled:!saving,decoration:const InputDecoration(labelText:'Kronologi / alasan koreksi'),maxLines:3,maxLength:500,validator:(v)=>v==null||v.trim().isEmpty?'Kronologi wajib diisi':null),
    TextFormField(controller:points,enabled:!saving,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Poin pengurangan (1–100)'),validator:(v){final n=int.tryParse(v?.trim()??'');return n==null||n<1||n>100?'Isi bilangan bulat 1–100':null;}),
    DropdownButtonFormField<String>(initialValue:status,isExpanded:true,decoration:const InputDecoration(labelText:'Status'),items:[for(final e in _violationStatuses.entries)DropdownMenuItem(value:e.key,child:Text(e.value))],onChanged:saving||widget.record==null?null:(v)=>setState(()=>status=v!)),
    const SizedBox(height:8),const Text('Satu laporan per siswa, tanggal dan jenis. Koreksi laporan yang sudah ada. Bolos dilaporkan setelah dikonfirmasi guru, bukan otomatis dari Alfa.'),
    if(error!=null)Text(error!,style:const TextStyle(color:AppColors.red)),if(saving)const LinearProgressIndicator(),
  ])))),actions:[TextButton(onPressed:saving?null:()=>Navigator.pop(context),child:const Text('Tutup')),FilledButton(onPressed:saving?null:save,child:const Text('Simpan'))]));
}
