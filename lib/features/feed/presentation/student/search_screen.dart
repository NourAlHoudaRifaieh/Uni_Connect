import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uni_connect/core/models/group_model.dart';
import 'package:uni_connect/core/models/post_model.dart';
import 'package:uni_connect/core/models/user_model.dart';
import 'package:uni_connect/core/widgets/custom_elevated_button.dart';
import 'package:uni_connect/core/widgets/custom_form_field.dart';
import 'package:uni_connect/features/auth/data/feed_access.dart';
import 'package:uni_connect/features/auth/data/group_repository.dart';
import 'package:uni_connect/features/auth/data/post_repository.dart';
import 'package:uni_connect/features/auth/data/subject_repository.dart';
import 'package:uni_connect/features/auth/data/user_repository.dart';
import 'package:uni_connect/features/feed/presentation/student/post_details_screen.dart';
import 'package:uni_connect/features/feed/presentation/widgets/search_post_card.dart';
import 'package:uni_connect/features/feed/presentation/widgets/search_student_card.dart';

class SearchScreen extends StatefulWidget{
  SearchScreen({super.key,});

  @override
  State<StatefulWidget> createState() {
    // TODO: implement createState
    return SearchScreenState();
  }
  
}
class SearchScreenState extends State<SearchScreen>{

  final TextEditingController _searchController = TextEditingController();
  int _selectedIndex = 0;
  final PostRepository _postRepository = PostRepository();
  final UserRepository _userRepository = UserRepository();
  final GroupRepository _groupRepository = GroupRepository();

  Map<String, GroupModel> _groupsMap = {};

  // Streams are created once, so typing in the search box does not reload the lists
  late final Stream<List<PostModel>> _postsStream = _postsInMySpecialty();
  late final Stream<List<UserModel>> _studentsStream = _studentsInMySpecialty();

  @override
  void initState(){
    super.initState();
    _loadGroups();
    _searchController.addListener((){
      setState(() {

      });
    });
  }

  @override
  void dispose(){
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadGroups() async{
    try{
      _groupRepository.watchAllGroups().listen((groups){
        if(mounted){
          setState(() {
            _groupsMap = {for (var g in groups ) g.groupId!: g};
          });
        }
      });
    }catch(e){
      // print('Error loading groups: $e');
    }
  }

  List<PostModel> _filteredPosts(List<PostModel> posts){
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return posts;
    
    return posts.where((post){
      final matchesDescription = post.description.toLowerCase().contains(query);
      final matchesSubject = post.subjectCode?.toLowerCase().contains(query) ?? false;
      final matchesCategory = post.categoryName?.toLowerCase().contains(query) ?? false;
      final matchesAuthor = post.authorName.toLowerCase().contains(query);

      return matchesDescription || matchesSubject || matchesCategory || matchesAuthor;
    }).toList();
  }

  List <UserModel> _filteredStudents(List<UserModel> students){
    final query = _searchController.text.trim().toLowerCase();

    final onlyStudents = students.where((student) => student.role != 'admin').toList();

    if (query.isEmpty) return onlyStudents;
    return onlyStudents.where((student){
      final matchesName = student.fullName.toLowerCase().contains(query);
      final matchesEmail = student.email.toLowerCase().contains(query);

      final matchesUserDept = student.department?.toLowerCase().contains(query) ?? false;
      final matchesUserMajor = student.major?.toLowerCase().contains(query) ?? false;
      final matchesUserYear = student.academicYear?.toLowerCase().contains(query) ?? false;

      final group = student.groupId != null ? _groupsMap[student.groupId] : null;
      final faculty = group?.faculty?.toLowerCase() ?? '';
      final groupMajor = group?.major?.toLowerCase() ?? '';
      final groupDept = group?.department?.toLowerCase() ?? '';
      final groupYear = group?.academicYear?.toLowerCase() ?? '';

      final matchesGroupFaculty = faculty.contains(query);
      final matchesGroupMajor = groupMajor.contains(query);
      final matchesGroupDept = groupDept.contains(query);
      final matchesGroupYear = groupYear.contains(query);

      return matchesName
          || matchesEmail
          || matchesUserDept
          || matchesUserMajor
          || matchesGroupFaculty
          || matchesGroupMajor
          || matchesGroupDept || matchesGroupYear;
    }).toList();
  }

  Stream<List<PostModel>> _postsInMySpecialty() {
    final subjectRepo = SubjectRepository();
    return _userRepository.watchCurrentUser().asyncExpand((user) {
      return subjectRepo.watchAllSubjects().asyncExpand((subjects){
        return _postRepository.watchAllPosts().map((posts){
          if(user == null || user.role == 'admin') return posts;
          final mine = FeedAccess.subjectIdsFor(user, subjects);
          return posts.where((p) => p.userId == user.userId || FeedAccess.canSee(p, user, mine)).toList();
        });
      });
    });
  }

  Stream<List<UserModel>> _studentsInMySpecialty() {
    final subjectRepo = SubjectRepository();
    return _userRepository.watchCurrentUser().asyncExpand((me) {
      return subjectRepo.watchAllSubjects().asyncExpand((subjects) {
        return _userRepository.watchAllUsers().map((users) {
          if (me == null || me.role == 'admin') return users;
          final mine = FeedAccess.subjectIdsFor(me, subjects);
          return users.where((u) =>
          u.userId == me.userId || FeedAccess.sharesSpace(me, u, mine, subjects)).toList();
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {

    // TODO: implement build
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Search',
                      style: GoogleFonts.inter(fontSize: 22, fontWeight:  FontWeight.bold)
                  ),
                  SizedBox(height:10),
                  CustomFormField(
                      hint: _selectedIndex ==0 ? 'Search posts...' : 'Search students by name...',
                      controller: _searchController,
                      prefixIcon: Icon(Icons.search,
                          color: Color(0xFFB5B5C3)
                      ),
                      validator: (value) => value!.isEmpty ? 'Cannot be empty' : null,
                  ),
                  SizedBox(height:10),
                  Row(
                    children: [
                      Expanded(
                          child: SizedBox(
                            height:50,
                            child: CustomElevatedButton(
                                selected: _selectedIndex==0,
                                text: 'Posts',
                                type: _selectedIndex == 0 ? ButtonType.elevated : ButtonType.outlined,
                                onPressed: (){
                                  setState(() {
                                    _selectedIndex =0;
                                  });
                                },
                            ),
                          ),
                      ),
                      SizedBox(width:10),
                      Expanded(
                          child: SizedBox(
                            height:50,
                            child: CustomElevatedButton(
                              selected: _selectedIndex==1,
                              text: 'Students',
                              type: _selectedIndex == 1 ? ButtonType.elevated : ButtonType.outlined,
                              onPressed: (){
                                setState(() {
                                  _selectedIndex =1;
                                });
                              },
                            ),
                          ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              height: 1,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xFFF1F5F9),
                    width:1.5,
                  ),
                ),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset:Offset(0,8),
                  ),
                ],
              ),
            ),
            SizedBox(height:15),
            Expanded(
                child: _selectedIndex ==0
                ? StreamBuilder<List<PostModel>>(
                    // stream: _postsInMySpecialty(),
                    stream: _postsStream,
                    builder: (context, snapshot){
                      if( snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData){
                        return Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                      final filteredPosts = _filteredPosts(snapshot.data ?? []);
                      if(filteredPosts.isEmpty){
                        return Center(
                          child: Text(
                            'No results found',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        );
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: filteredPosts.length,
                        itemBuilder: (context, index) {
                          final post = filteredPosts[index];
                          return SearchPostCard(
                              post: post,
                              onTap: () async {
                                await  Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context)=> PostDetailsScreen(post: post)),
                                );
                                setState(() {

                                });
                              }
                          );
                        },
                      );
                    }
                  )
                : StreamBuilder<List<UserModel>>(
                    // stream:_studentsInMySpecialty(),
                    stream: _studentsStream,
                    builder: (context, snapshot){
                      if(snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData){
                        return Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                      final filteredStudents = _filteredStudents(snapshot.data ?? []);
                      if(filteredStudents.isEmpty){
                        return Center(
                          child: Text(
                            'No results found......',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        );
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: filteredStudents.length,
                        itemBuilder: (context, index) {
                          return SearchStudentCard(
                            user: filteredStudents[index],
                          );
                        },
                      );
                    },
                  )
            ),
          ],
        ),
      ),
    );
  }
  
}