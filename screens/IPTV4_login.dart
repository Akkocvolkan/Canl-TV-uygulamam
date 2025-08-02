import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_second_project/IPTV4/screens/admin_panel.dart';
import 'package:flutter_second_project/IPTV4/screens/kullan%C4%B1c%C4%B1_panel.dart';
import 'package:flutter_second_project/IPTV4/services/IPTV4_login_services.dart';

class IPTV extends StatefulWidget {
  @override
  State<IPTV> createState() => _IPTVState();
}
enum FormType {login,register}

class _IPTVState extends State<IPTV> {

  TextEditingController _nameController=TextEditingController();
  TextEditingController _phoneController=TextEditingController();
  TextEditingController _emailController=TextEditingController();
  TextEditingController _passwordController=TextEditingController();
  TextEditingController _repeatpasswordController=TextEditingController();
  String? errorMessage;
  bool _isObscure=true;
  bool _isRepeatObscure=true;

  String _selectedRole='user';
  

  final _formKey=GlobalKey<FormState>();
  FormType _formType=FormType.login;

  @override
  void dispose(){
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _repeatpasswordController.dispose();
    super.dispose();
  }

  Future<void>register()async{
    if(!_formKey.currentState!.validate())return;
    if(_passwordController.text.trim()  !=_repeatpasswordController.text.trim()){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Parolalar Eşleşmiyor')));
      return;
    }
    try{
      await Iptv4LoginServices().Register(email: _emailController.text.trim(),
       password: _passwordController.text.trim());
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Kayıt Başarılı',style: TextStyle(fontSize: 16,color: Colors.green,fontWeight: FontWeight.bold),)));
       setState(() {
         _formType=FormType.login;
       });
       final uid=Iptv4LoginServices().Currentuser!.uid;
       await FirebaseFirestore.instance.collection('tv').doc(uid).set({
        'name':_nameController.text.trim(),
        'phone':_phoneController.text.trim(),
        'email':_emailController.text.trim(),
        'password':_passwordController.text.trim(),
        'repeatpassword':_repeatpasswordController.text.trim(),
        'timeStamp':FieldValue.serverTimestamp(),
        'role':_selectedRole,
       });
       
      
    }on FirebaseAuthException catch(e){
      setState(() {
        errorMessage=e.message;
      });
    }
  }
  Future<void>signIn()async{
    if(!_formKey.currentState!.validate())return;

    try{
      await Iptv4LoginServices().signIn(email: _emailController.text.trim(),
     password: _passwordController.text.trim());
     final uid=FirebaseAuth.instance.currentUser!.uid;
     final doc=await FirebaseFirestore.instance.collection('tv').doc(uid).get();
     if(doc.exists){
      final role=doc.data()?['role']??'user';
      if(role=='admin'){
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>AdminPanelk()));
      }else{
        Navigator.pushReplacement(context, MaterialPageRoute(builder:(context)=>KullaniciPanelv()));
      }
     }



     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Giriş Başarılı')));
    }on FirebaseAuthException catch(e){
      setState(() {
        errorMessage=e.message;
      });
    }
  }
  Widget build(BuildContext context) {
    final isRegister=_formType==FormType.register;
    return Scaffold(
      appBar: AppBar(
        title: Text('Login Page'),
        centerTitle: true,
        backgroundColor: Colors.orange,
      ),
      body: Padding(padding: EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(children: [
            if(isRegister)...[
              _buildTextField(_nameController, 'Adınız',validator: (value) =>value!.isEmpty? 'İsim değeri boş olamaz' :null),
              _buildSizedBox(),
              _buildTextField(_phoneController, 'Telefon Numaranız',keyboardType: TextInputType.phone,
              validator: (value) =>value!.length<10 ?'Telefon Numarası 10 haneden küçük olamaz':null ,),
              _buildSizedBox(),
              _buildRoleDropdown(),
              _buildSizedBox(),
              

            ],
            _buildTextField(_emailController, 'E-mail Adresiniz',keyboardType: TextInputType.emailAddress,
            validator: (value) =>value!.isEmpty || !value.contains('@') ?'Geçerli Bir E-mail Giriniz':null ,
            ),
            _buildSizedBox(),
            _buildTextField(_passwordController, 'Parola',
            obscureText: _isObscure,
            suffixIcon: _buildSuffixIcon(),
            validator: (value) =>(value!.isEmpty ||value.length<6 )?'Parola 6 karakterden boş olamaz':null ,
            ),
            _buildSizedBox(),
            if(isRegister)...[
              _buildTextField(_repeatpasswordController, 'Confirm Parola',
              obscureText: _isRepeatObscure,
              suffixIcon: _buildRepeatSuffixIcon(),


              validator: (value) =>value!.isEmpty ||value!=_passwordController.text ?'Parolalar Eşleşmiyor':null ,
              ),
              _buildSizedBox(),
            ],
            _buildSizedBox(),
            if(errorMessage !=null)
            Padding(padding: EdgeInsets.only(bottom: 16),
            child: Text(errorMessage!,style: TextStyle(color: Colors.red),),
            ),
            _buildSizedBox(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple
              ),
              onPressed: (){
              
              (isRegister)? register():signIn();

            }, child: Text(isRegister ? 'Kayıt Ol':'Giriş Yap',style: TextStyle(fontSize: 16,color: Colors.white),)),

            TextButton(onPressed: (){
              setState(() {
                _formType=isRegister ?FormType.login:FormType.register;
              });
            },
             child: Text(isRegister ?'Zaten Hesabınız var mı giriş yapın':'Hesabınız yok mu kayıt ol'))


          ],),
        )),
      ),
    );
  }
  Widget _buildTextField(
    TextEditingController controller,
    String label,{
      
      bool obscureText=false,
      Widget? suffixIcon,
      TextInputType? keyboardType,
      String? Function(String?)? validator,
      
    }
  )
  {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey,width: 2),
        ),
        suffixIcon: suffixIcon,
      ),
      validator: validator,
      
      
    );
  }
  Widget _buildSizedBox()
  {
    return SizedBox(height: 16,);
  }
  Widget _buildSuffixIcon()
  {
    return IconButton(onPressed: (){
      setState(() {
        _isObscure = !_isObscure;
      });
    }, icon: Icon(_isObscure ?Icons.visibility:Icons.visibility_off));
  }
  
  Widget  _buildRepeatSuffixIcon() {
    return IconButton(onPressed: (){
      setState(() {
        _isRepeatObscure = !_isRepeatObscure;
      });
    }, icon: Icon(_isRepeatObscure ?Icons.visibility:Icons.visibility_off));
  }
  Widget _buildRoleDropdown(){
    return DropdownButtonFormField<String>(
      value: _selectedRole,
      decoration: InputDecoration(
        labelText: 'Kullanıcı Tipi',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey,width: 2),
        )
      ),
      items:const[
        DropdownMenuItem(
          value: 'user',
          child: Text('Kullanıcı')),
          DropdownMenuItem(
            value: 'admin',
            child: Text('Yönetici'))
      ] , onChanged: (value){
        setState(() {
          _selectedRole= value!;
          ;
        });
      });
  }
  
}