import 'package:flutter/material.dart';
import 'package:uni_connect/core/models/group_model.dart';
import 'package:uni_connect/core/models/post_model.dart';
import 'package:uni_connect/core/models/subject_model.dart';
import 'package:uni_connect/core/models/user_model.dart';
import 'package:uni_connect/features/auth/data/group_repository.dart';
import 'package:uni_connect/features/auth/data/post_repository.dart';
import 'package:uni_connect/features/auth/data/subject_repository.dart';
import 'package:uni_connect/features/auth/data/user_repository.dart';
import 'package:uni_connect/features/feed/presentation/admin/admin_groups_screen.dart';
import 'package:uni_connect/features/feed/presentation/admin/admin_posts_screen.dart';
import 'package:uni_connect/features/feed/presentation/admin/admin_subjects_screen.dart';
import 'package:uni_connect/features/feed/presentation/admin/admin_users_screen.dart';
import 'package:uni_connect/features/feed/presentation/student/create_post_screen.dart';
import 'package:uni_connect/features/feed/presentation/student/profile_screen.dart';
import 'package:uni_connect/features/feed/presentation/widgets/dashboard_manage_stat_card.dart';
import 'package:uni_connect/features/feed/presentation/widgets/dashboard_stat_card.dart';

class AdminDashboardScreen extends StatefulWidget {
  AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  _AdminDashboardScreenState createState() {
    return _AdminDashboardScreenState();
  }
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final UserRepository _userRepository = UserRepository();
  final SubjectRepository _subjectRepository = SubjectRepository();
  final PostRepository _postRepository = PostRepository();
  final GroupRepository _groupRepository = GroupRepository();


  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      backgroundColor: Color(0xFF1D61FF).withOpacity(0.02),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(15),
          child:Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //Top Stats Cards
              StreamBuilder<List<UserModel>>(
                  stream: _userRepository.watchAllUsers(),
                  builder: (context, userSnap){
                    final allUsers = userSnap.data ?? [];
                    // Total Students "students only" admin excluded
                    final userCount = allUsers.where((u) => u.role != "admin").length;
                    return StreamBuilder<List<SubjectModel>>(
                      stream: _subjectRepository.watchAllSubjects(),
                      builder: (context, subjectSnap){
                        final subjectCount = subjectSnap.data?.length ?? 0;
                        return StreamBuilder<List<PostModel>>(
                            stream: _postRepository.watchAllPosts(),
                            builder: (context, postSnap){
                              final postCount = postSnap.data?.length ?? 0;
                              return StreamBuilder<List<GroupModel>>(
                                  stream: _groupRepository.watchAllGroups(),
                                  builder: (context, groupSnap){
                                    final groupCount = groupSnap.data?.length ?? 0;
                                    return GridView.count(
                                      crossAxisCount: 2,
                                      shrinkWrap: true,
                                      physics: NeverScrollableScrollPhysics(),
                                      crossAxisSpacing: 15,
                                      mainAxisSpacing: 15,
                                      childAspectRatio: 1.20,
                                      children: [
                                        DashboardStatCard(
                                          icon: Icons.people_alt_outlined,
                                          title: '$userCount',
                                          subTitle: 'Total Students',
                                          // isPrimary:  true,
                                        ),
                                        DashboardStatCard(
                                          icon: Icons.menu_book_outlined,
                                          title: '$subjectCount',
                                          subTitle: 'Total Subjects',
                                        ),
                                        DashboardStatCard(
                                          icon: Icons.article_outlined,
                                          title: '$postCount',
                                          subTitle: 'Total Posts',
                                        ),
                                        DashboardStatCard(
                                          icon: Icons.groups_outlined,
                                          title: '$groupCount',
                                          subTitle: 'Active Groups',
                                        ),
                                      ],
                                    );
                                  }
                              );
                            }
                        );
                      },
                    );
                  }
              ),
              SizedBox(height:15),
              StreamBuilder<List<GroupModel>>(
                  stream: _groupRepository.watchAllGroups(),
                  builder: (context, groupSnap){
                    final groupsCount = groupSnap.data?.length ?? 0;
                    return StreamBuilder<List<SubjectModel>>(
                        stream: _subjectRepository.watchAllSubjects(),
                        builder: (context, subjectSnap){
                          final subjectsCount = subjectSnap.data?.length ?? 0;
                          return StreamBuilder<List<PostModel>>(
                              stream: _postRepository.watchAllPosts(),
                              builder: (context, postSnap){
                                final postsCount = postSnap.data?.length ?? 0;
                                return  GridView.count(
                                  crossAxisCount: 2,
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  crossAxisSpacing: 15,
                                  mainAxisSpacing: 15,
                                  childAspectRatio: 1.60,
                                  children: [
                                    DashboardManageStatCard(
                                      icon: Icons.people_alt_outlined,
                                      title: 'Manage Groups',
                                      subTitle: '$groupsCount academic groups',
                                      isPrimary: true,
                                      onTap: (){
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (context) => AdminGroupsScreen(isStandalone: true)),
                                        );
                                        if(mounted){
                                          setState(() {

                                          });
                                        }
                                      },
                                    ),
                                    DashboardManageStatCard(
                                      icon: Icons.menu_book_outlined,
                                      title: 'Manage Subjects',
                                      subTitle: '$subjectsCount subjects',
                                      onTap: (){
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (context)=> AdminSubjectsScreen(isStandalone: true)),
                                        );
                                        if(mounted){
                                          setState(() {

                                          });
                                        }
                                      },
                                    ),
                                    DashboardManageStatCard(
                                      icon: Icons.article_outlined,
                                      title: 'Manage Posts',
                                      subTitle: '$postsCount posts',
                                      onTap: (){
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (context)=> AdminPostsScreen(isStandalone: true,)),
                                        );
                                        if(mounted){
                                          setState(() {

                                          });
                                        }
                                      },
                                    ),
                                    DashboardManageStatCard(
                                      icon: Icons.person_2_outlined,
                                      title: 'View Students',
                                      subTitle: 'Browse all students',
                                      onTap: (){
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(builder: (context) => AdminUsersScreen(isStandalone: true)),
                                        );
                                        if(mounted){
                                          setState(() {

                                          });
                                        }
                                      },
                                    ),
                                    DashboardManageStatCard(
                                        title: 'My Profile',
                                        icon: Icons.person_outline,
                                        subTitle: 'Edit your info',
                                        onTap: (){
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(builder: (context)=> ProfileScreen()),
                                          );
                                          if(mounted){
                                            setState(() {

                                            });
                                          }
                                        },
                                    ),
                                    DashboardManageStatCard(
                                      icon: Icons.add_outlined,
                                      title: 'Create Post',
                                      subTitle: 'AI categorization',
                                      onTap: (){
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (context)=> CreatePostScreen()),
                                        );
                                        if(mounted){
                                          setState(() {

                                          });
                                        }
                                      },
                                    ),
                                  ],
                                );
                              }
                          );
                        }
                    );
                  }
              ),
            ],
          ),
        ),
      ),
    );
  }
}