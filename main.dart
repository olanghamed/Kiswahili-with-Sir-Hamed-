
import 'package:flutter/material.dart';
void main()=>runApp(const MaterialApp(debugShowCheckedModeBanner:false,home:Portal()));
class Portal extends StatefulWidget {const Portal({super.key}); @override State<Portal> createState()=>_PortalState();}
class Student {
 Student(this.name,this.email);
 String name,email; DateTime? admission,graduation; bool public=true,paid=false; Set<int> lessons={}; Map<String,int> scores={};
}
class PortalState extends State<Portal>{
 final name=TextEditingController(),email=TextEditingController(),sms=TextEditingController();
 final students=<Student>[]; Student? current; bool teacher=false, premium=false; String role='Student';
 final lessons=['Greetings: Jambo, Habari, Asante','Introductions: Jina langu ni...','Numbers: Moja, Mbili, Tatu','Everyday words: Tafadhali, Ndiyo, Hapana'];
 final questions=<String,List<List<String>>>{
 'Lesson 1 quiz':[['What does Asante mean?','Thank you','Hello','Goodbye'],['What is a common greeting?','Jambo','Tafadhali','Mbili']],
 'Lesson 2 quiz':[['What does Jina langu ni mean?','My name is','Good morning','Thank you'],['What is jina?','Name','Number','Water']],
 'Lesson 3 quiz':[['What number is Moja?','One','Two','Three'],['What number is Tatu?','Three','One','Two']],
 'Lesson 4 quiz':[['What does Ndiyo mean?','Yes','No','Please'],['What does Tafadhali mean?','Please','Goodbye','No']],
 'Final exam':[['What does Habari mean as a greeting?','How are things?','Goodbye','Thank you'],['What does Asante mean?','Thank you','Please','No'],['What does Mbili mean?','Two','Three','One'],['What does Hapana mean?','No','Yes','Please'],['What does Jina langu ni mean?','My name is','Good morning','Goodbye'],['What does Moja mean?','One','Two','Three'],['What does Ndiyo mean?','Yes','No','Three'],['What does Tafadhali mean?','Please','Thank you','No'],['What does Tatu mean?','Three','Two','One'],['What does Jambo mean?','Hello','Goodbye','Please']]
 };
 double average(Student s)=>s.scores.isEmpty?0:s.scores.values.reduce((a,b)=>a+b)/s.scores.length;
 String date(DateTime? d)=>d==null?'Not set':'${d.day}/${d.month}/${d.year}';
 void note(String s)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));
 Future<void> chooseDate(Student s,bool graduation) async{
 final d=await showDatePicker(context:context,initialDate:DateTime.now(),firstDate:graduation?(s.admission??DateTime(2000)):DateTime(2000),lastDate:DateTime(2100));
 if(d!=null)setState((){if(graduation){s.graduation=d;}else{s.admission=d;}});
 }
 void payment(String purpose,int amount,VoidCallback approve){
 sms.clear(); showDialog(context:context,builder:(ctx)=>AlertDialog(title:Text('$purpose — KSh $amount'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('M-PESA: 0116825766 (Hamed Olang)'),TextField(controller:sms,maxLines:4,decoration:const InputDecoration(labelText:'Paste M-PESA message (demo)')),const Text('Visa and PayPal are not connected. Demo approval does not charge or verify money.') ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:(){if(sms.text.trim().isEmpty)return;Navigator.pop(ctx);approve();note('Demo access granted. No real payment was verified.');},child:const Text('Simulate approval'))]));
 }
 void register(){
 if(name.text.trim().isEmpty||!email.text.contains('@')){note('Enter your name and valid email.');return;}
 if(role=='Teacher'){note('Teacher demo access only. No fee collected.');setState(()=>teacher=true);return;}
 final s=students.where((s)=>s.email==email.text.trim()).toList();
 final student=s.isEmpty?Student(name.text.trim(),email.text.trim()):s.first;
 if(s.isNotEmpty){setState(()=>current=student);return;}
 payment('Student registration',55,(){setState((){student.paid=true;students.add(student);current=student;});});
 }
 void assessment(Student s,String title){
 final qs=questions[title]!; final answers=<int,int>{}; bool submitted=false; int score=0;
 showDialog(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,update)=>AlertDialog(title:Text(title),content:SizedBox(width:400,child:ListView(shrinkWrap:true,children:[for(int i=0;i<qs.length;i++) ...[Text('${i+1}. ${qs[i][0]}'),for(int j=1;j<qs[i].length;j++) RadioListTile<int>(dense:true,title:Text(qs[i][j]),value:j,groupValue:answers[i],onChanged:submitted?null:(v)=>update(()=>answers[i]=v!))],if(submitted)Text('Score: $score% — ${score>=50?'Pass':'Try again'}') ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Close')),if(!submitted)FilledButton(onPressed:(){if(answers.length!=qs.length){note('Answer every question.');return;} update((){score=(100*answers.values.where((v)=>v==1).length/qs.length).round();submitted=true;});setState(()=>s.scores[title]=score);},child:const Text('Submit'))])));
 }
 Widget ranking(){final sorted=[...students]..sort((a,b)=>average(b).compareTo(average(a)));return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Leaderboard (average scores, ties share rank)'),for(final s in sorted.where((s)=>s.public)) ListTile(leading:CircleAvatar(child:Text('${sorted.indexWhere((t)=>average(t)==average(s))+1}')),title:Text(s.name),trailing:Text('${average(s).toStringAsFixed(1)}%')),if(sorted.isEmpty)const Text('No students yet.')]);}
 Widget studentPage(Student s)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Welcome, ${s.name}',style:Theme.of(context).textTheme.headlineSmall),Text('Admission: ${date(s.admission)}'),Text('Graduation: ${date(s.graduation)}'),TextButton(onPressed:()=>chooseDate(s,false),child:const Text('Set admission date')),SwitchListTile(title:const Text('Show my name on leaderboard'),value:s.public,onChanged:(v)=>setState(()=>s.public=v)),for(int i=0;i<lessons.length;i++)...[
 ListTile(leading:Checkbox(value:s.lessons.contains(i),onChanged:(v)=>setState((){if(v==true){s.lessons.add(i);}else{s.lessons.remove(i);}})),title:Text(lessons[i]),subtitle:Text('Quiz score: ${s.scores['Lesson ${i+1} quiz']??'Not taken'}')),
 TextButton(onPressed:s.lessons.contains(i)?()=>assessment(s,'Lesson ${i+1} quiz'):null,child:const Text('Take lesson quiz'))],
 ListTile(title:const Text('Final examination'),subtitle:Text('Score: ${s.scores['Final exam']??'Not taken'}'),trailing:FilledButton(onPressed:s.lessons.length==lessons.length?()=>assessment(s,'Final exam'):null,child:const Text('Start'))),
 ListTile(title:const Text('Premium — KSh 690/month'),subtitle:Text(premium?'Demo active':'Not connected'),onTap:()=>payment('Premium',690,()=>setState(()=>premium=true))),
 ranking()]);
 Widget teacherPage()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Teacher demo dashboard',style:TextStyle(fontSize:24)),for(final s in students)Card(child:ListTile(title:Text(s.name),subtitle:Text('${s.email}\nAdmission: ${date(s.admission)}\nGraduation: ${date(s.graduation)}\nFinal: ${s.scores['Final exam']??'Not taken'}'),isThreeLine:true,trailing:TextButton(onPressed:s.admission!=null&&s.lessons.length==lessons.length&&(s.scores['Final exam']??0)>=50?()=>chooseDate(s,true):null,child:const Text('Set graduation')))),ranking()]);
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Kiswahili with Sir Hamed'),actions:[if(current!=null||teacher)IconButton(onPressed:()=>setState((){current=null;teacher=false;}),icon:const Icon(Icons.logout))]),body:ListView(padding:const EdgeInsets.all(20),children:[const Text('Jambo! 🇰🇪',style:TextStyle(fontSize:28,fontWeight:FontWeight.bold)),if(current==null&&!teacher)...[TextField(controller:name,decoration:const InputDecoration(labelText:'Full name')),TextField(controller:email,decoration:const InputDecoration(labelText:'Email')),DropdownButton<String>(value:role,items:['Student','Teacher'].map((r)=>DropdownMenuItem(value:r,child:Text(r))).toList(),onChanged:(v)=>setState(()=>role=v!)),FilledButton(onPressed:register,child:Text('Register / open demo — KSh ${role=='Student'?55:150}'))]else if(teacher)teacherPage() else studentPage(current!),const Divider(),const Text('Support: olanghamed@gmail.com\nInquiries: 0100027446\nM-PESA: 0116825766'),const Text('DEMO ONLY: records reset on restart; teacher access and payment approval are simulated. No real authentication, payment, certificate, timer or server.',style:TextStyle(fontSize:12))]));
}
