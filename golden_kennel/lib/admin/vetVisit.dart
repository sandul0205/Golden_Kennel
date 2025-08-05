import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// ─ Models ─────────────────────────────────────────────────────
class Pet {
  final int petId;
  final String name;
  final String type;
  Pet({required this.petId, required this.name, required this.type});
  factory Pet.fromJson(Map<String,dynamic> j) => Pet(
    petId: j['petId'], name: j['name'], type: j['type']
  );
}

class VetVisit {
  final int visitId;
  final String visitedReason;
  final String visitDate;
  final double currentWeight;
  final String? nextVisitDate, nextVisitReason, nextVaccineDate, nextVaccineName;

  VetVisit({
    required this.visitId,
    required this.visitedReason,
    required this.visitDate,
    required this.currentWeight,
    this.nextVisitDate,
    this.nextVisitReason,
    this.nextVaccineDate,
    this.nextVaccineName,
  });

  factory VetVisit.fromJson(Map<String,dynamic> j) => VetVisit(
    visitId: j['visitId'],
    visitedReason: j['visitedReason'],
    visitDate: j['visitDate'],
    currentWeight: (j['currentWeight'] as num).toDouble(),
    nextVisitDate: j['nextVisitDate'],
    nextVisitReason: j['nextVisitReason'],
    nextVaccineDate: j['nextVaccineDate'],
    nextVaccineName: j['nextVaccineName'],
  );
}

// ─ Service ────────────────────────────────────────────────────
class VetVisitService {
  static const _base = 'http://localhost:3000';

  static Future<List<Pet>> fetchPets() async {
    final r = await http.get(Uri.parse('$_base/pets'));
    if (r.statusCode==200) {
      return (jsonDecode(r.body)['pets'] as List)
          .map((e) => Pet.fromJson(e)).toList();
    }
    throw Exception('fetchPets ${r.statusCode}');
  }

  static Future<List<VetVisit>> fetchVisits(int petId) async {
    final r = await http.post(
      Uri.parse('$_base/adminVetvisitData'),
      headers:{'Content-Type':'application/json'},
      body: jsonEncode({'petId':petId}),
    );
    if (r.statusCode==200) {
      return (jsonDecode(r.body)['visits'] as List)
          .map((e)=>VetVisit.fromJson(e)).toList();
    }
    throw Exception('fetchVisits ${r.statusCode}');
  }

  static Future<bool> createVisit(VetVisit v, int petId) async {
    final r = await http.post(
      Uri.parse('$_base/adminVetvisit'),
      headers:{'Content-Type':'application/json'},
      body: jsonEncode({
        'petId': petId,
        'visitedReason': v.visitedReason,
        'date': v.visitDate,
        'currentWeight': v.currentWeight,
        'nextVisitDate': v.nextVisitDate,
        'nextVisitReason': v.nextVisitReason,
        'nextVaccineDate': v.nextVaccineDate,
        'nextVaccineName': v.nextVaccineName,
      }),
    );
    if (r.statusCode==200) {
      return jsonDecode(r.body)['success'] as bool;
    }
    throw Exception('create ${r.statusCode}');
  }

  static Future<bool> updateVisit(VetVisit v) async {
    final r = await http.put(
      Uri.parse('$_base/adminVetvisit/${v.visitId}'),
      headers:{'Content-Type':'application/json'},
      body: jsonEncode({
        'visitedReason': v.visitedReason,
        'date': v.visitDate,
        'currentWeight': v.currentWeight,
        'nextVisitDate': v.nextVisitDate,
        'nextVisitReason': v.nextVisitReason,
        'nextVaccineDate': v.nextVaccineDate,
        'nextVaccineName': v.nextVaccineName,
      }),
    );
    if (r.statusCode==200) return jsonDecode(r.body)['success'] as bool;
    throw Exception('update ${r.statusCode}');
  }

  static Future<bool> deleteVisit(int id) async {
    final r = await http.delete(Uri.parse('$_base/adminVetvisit/$id'));
    if (r.statusCode==200) return jsonDecode(r.body)['success'] as bool;
    throw Exception('delete ${r.statusCode}');
  }
}


// ─ UI ─────────────────────────────────────────────────────────
class VetVisitPage extends StatefulWidget {
  @override
  _VetVisitPageState createState() => _VetVisitPageState();
}

class _VetVisitPageState extends State<VetVisitPage>
    with SingleTickerProviderStateMixin {
  late TabController _tc;

  List<Pet> pets = [];
  Pet? selected;
  List<VetVisit> visits = [];

  bool loading = false, submitting = false;
  VetVisit? _editing;

  final _formKey = GlobalKey<FormState>();
  final _reason  = TextEditingController();
  final _date    = TextEditingController();
  final _weight  = TextEditingController();
  final _nDate   = TextEditingController();
  final _nReason = TextEditingController();
  final _vDate   = TextEditingController();
  final _vName   = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tc = TabController(length:2,vsync:this)
      ..addListener((){ if(_tc.index==0) _loadVisits(); });
    _loadPets();
  }

  Future _loadPets() async {
    setState(()=>loading=true);
    pets = await VetVisitService.fetchPets();
    setState(()=>loading=false);
  }

  Future _loadVisits() async {
    if(selected==null) return;
    setState(()=>loading=true);
    visits = await VetVisitService.fetchVisits(selected!.petId);
    setState(()=>loading=false);
  }

  void _startEdit(VetVisit v){
    _editing=v;
    _reason.text=v.visitedReason;
    _date.text=v.visitDate;
    _weight.text=v.currentWeight.toString();
    _nDate.text=v.nextVisitDate??'';
    _nReason.text=v.nextVisitReason??'';
    _vDate.text=v.nextVaccineDate??'';
    _vName.text=v.nextVaccineName??'';
    _tc.animateTo(1);
  }

  Future _save() async {
    if(_editing==null){
      // create
      final v = VetVisit(
        visitId:0,
        visitedReason:_reason.text,
        visitDate:_date.text,
        currentWeight:double.parse(_weight.text),
        nextVisitDate:_nDate.text.isNotEmpty?_nDate.text:null,
        nextVisitReason:_nReason.text.isNotEmpty?_nReason.text:null,
        nextVaccineDate:_vDate.text.isNotEmpty?_vDate.text:null,
        nextVaccineName:_vName.text.isNotEmpty?_vName.text:null,
      );
      await VetVisitService.createVisit(v, selected!.petId);
    } else {
      // update
      final v = VetVisit(
        visitId:_editing!.visitId,
        visitedReason:_reason.text,
        visitDate:_date.text,
        currentWeight:double.parse(_weight.text),
        nextVisitDate:_nDate.text.isNotEmpty?_nDate.text:null,
        nextVisitReason:_nReason.text.isNotEmpty?_nReason.text:null,
        nextVaccineDate:_vDate.text.isNotEmpty?_vDate.text:null,
        nextVaccineName:_vName.text.isNotEmpty?_vName.text:null,
      );
      await VetVisitService.updateVisit(v);
      _editing=null;
    }
    _formKey.currentState!.reset();
    _loadVisits();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content:Text('Saved successfully'))
    );
  }

  Future _remove(int id) async {
    final ok = await showDialog<bool>(
      context:context,
      builder:(c)=>AlertDialog(
        title:Text('Delete?'),
        content:Text('Are you sure you want to delete this visit?'),
        actions:[
          TextButton(onPressed:()=>Navigator.pop(c,false),child:Text('Cancel')),
          TextButton(onPressed:()=>Navigator.pop(c,true),child:Text('Delete')),
        ],
      )
    );
    if(ok==true){
      await VetVisitService.deleteVisit(id);
      _loadVisits();
    }
  }

  Future _pickDate(TextEditingController ctl) async {
    final now = DateTime.now();
    final dt = await showDatePicker(
      context:context,
      initialDate:now,
      firstDate:DateTime(now.year-5),
      lastDate:DateTime(now.year+5),
    );
    if(dt!=null) ctl.text=dt.toIso8601String().split('T').first;
  }

  @override
  void dispose(){
    _reason.dispose();
    _date.dispose();
    _weight.dispose();
    _nDate.dispose();
    _nReason.dispose();
    _vDate.dispose();
    _vName.dispose();
    _tc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext ctx){
    return Scaffold(
      appBar:AppBar(
        title:Text('Vet Visits'),
        bottom:TabBar(
          controller:_tc,
          tabs:[
            Tab(icon:Icon(Icons.history),text:'History'),
            Tab(icon:Icon(Icons.add),    text:'New Visit'),
          ],
        ),
      ),
      body:loading
        ?Center(child:CircularProgressIndicator())
        :TabBarView(
          controller:_tc,
          children:[
            _historyTab(),
            _formTab(),
          ],
        ),
    );
  }

  Widget _historyTab()=>Padding(
    padding:EdgeInsets.all(16),
    child:Column(children:[
      DropdownButtonFormField<Pet>(
        decoration:InputDecoration(
          labelText:'Select Pet',
          border:OutlineInputBorder(),
          prefixIcon:Icon(Icons.pets),
        ),
        items:pets.map((p)=>DropdownMenuItem(
          value:p,child:Text('${p.name} (${p.type})')
        )).toList(),
        value:selected,
        onChanged:(p){ setState(()=>selected=p); _loadVisits(); },
      ),
      SizedBox(height:16),
      Expanded(
        child: visits.isEmpty
          ?Center(child:Text('No visits yet'))
          :ListView.builder(
            itemCount:visits.length,
            itemBuilder:(_,i){
              final v=visits[i];
              return Card(
                margin:EdgeInsets.only(bottom:12),
                shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(8)),
                child: ListTile(
                  leading:Icon(Icons.medical_services),
                  title:Text(v.visitedReason),
                  subtitle:Text(
                    'Date: ${v.visitDate}\nWeight: ${v.currentWeight}',
                  ),
                  trailing:Row(
                    mainAxisSize:MainAxisSize.min,
                    children:[
                      IconButton(
                        icon:Icon(Icons.edit),
                        onPressed:()=>_startEdit(v),
                      ),
                      IconButton(
                        icon:Icon(Icons.delete),
                        onPressed:()=>_remove(v.visitId),
                      ),
                    ],
                  ),
                ),
              );
            }
          ),
      ),
    ]),
  );

  Widget _formTab()=>Padding(
    padding:EdgeInsets.all(16),
    child:Form(
      key:_formKey,
      child:ListView(children:[
        DropdownButtonFormField<Pet>(
          decoration:InputDecoration(
            labelText:'Select Pet',
            border:OutlineInputBorder(),
            prefixIcon:Icon(Icons.pets),
          ),
          items:pets.map((p)=>DropdownMenuItem(
            value:p,child:Text('${p.name} (${p.type})')
          )).toList(),
          value:selected,
          onChanged:(p)=>setState(()=>selected=p),
          validator:(v)=>v==null?'Required':null,
        ),

        SizedBox(height:12),
        _buildText(_reason,'Reason',Icons.edit,required:true),
        SizedBox(height:12),
        _buildDate(_date,'Date',Icons.calendar_today,required:true),
        SizedBox(height:12),
        _buildText(_weight,'Weight',Icons.line_weight,keyboardType:TextInputType.number,required:true),
        SizedBox(height:12),
        _buildDate(_nDate,'Next Visit Date',Icons.calendar_view_day),
        SizedBox(height:12),
        _buildText(_nReason,'Next Visit Reason',Icons.note),
        SizedBox(height:12),
        _buildDate(_vDate,'Next Vaccine Date',Icons.local_hospital),
        SizedBox(height:12),
        _buildText(_vName,'Vaccine Name',Icons.medical_services),

        SizedBox(height:20),
        ElevatedButton.icon(
          onPressed:submitting?null:_save,
          icon:submitting
            ?SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white))
            :Icon(Icons.save),
          label:Text(_editing==null?'Save Visit':'Update Visit'),
        ),
      ]),
    ),
  );

  Widget _buildText(TextEditingController ctl,String label,IconData icon,{
    TextInputType keyboardType=TextInputType.text,bool required=false
  }){
    return TextFormField(
      controller:ctl,
      decoration:InputDecoration(labelText:label,border:OutlineInputBorder(),prefixIcon:Icon(icon)),
      keyboardType:keyboardType,
      validator: required
        ?(v)=>v==null||v.isEmpty?'Required':null
        :null,
    );
  }

  Widget _buildDate(TextEditingController ctl,String label,IconData icon,{bool required=false}){
    return TextFormField(
      controller:ctl,
      readOnly:true,
      decoration:InputDecoration(
        labelText:label,border:OutlineInputBorder(),
        prefixIcon:Icon(icon),
        suffixIcon:IconButton(icon:Icon(Icons.calendar_today),onPressed:()=>_pickDate(ctl)),
      ),
      validator: required
        ?(v)=>v==null||v.isEmpty?'Required':null
        :null,
    );
  }
}
