import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uni_connect/core/models/reply_model.dart';
import 'package:uni_connect/features/auth/data/reply_repository.dart';
import 'package:uni_connect/features/auth/data/user_repository.dart';
import 'package:uni_connect/features/feed/presentation/widgets/content_owner_menu.dart';
import 'package:uni_connect/features/feed/presentation/widgets/delete_reply_dialog.dart';
import 'package:uni_connect/features/feed/presentation/widgets/edit_reply_dialog.dart';

class CommentCard extends StatelessWidget {

  final ReplyModel reply;
  final VoidCallback? onReply;

  const CommentCard({
    super.key,
    required this.reply,
    this.onReply,
  });

  @override
  Widget build(BuildContext context) {
    // TODO: implement build

    final me = UserRepository.cachedDocId;
    final isMine = reply.userId.isNotEmpty && (reply.userId == me || reply.userId == FirebaseAuth.instance.currentUser?.uid);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding:  EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: Color(0xFF1D61FF),
                    child: Text(
                      reply.authorInitials,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  SizedBox(width:8),
                  Text(
                    reply.formattedAuthorName,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if(reply.authorRole == 'admin')
                    Container(
                      margin: EdgeInsets.only(left:6),
                      padding: EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color:Color(0xFF2563EB).withValues(alpha:0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Admin',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color:Color(0xFF2563EB),
                        ),
                      ),
                    ),
                ],
              ),
              Row(
                children: [
                  if (reply.isEdited)
                    Text(
                      ' (Edited)',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  SizedBox(width:8),
                  Text(
                    reply.timeAgo,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  if (isMine)
                    ContentOwnerMenu(
                        ownerId: reply.userId,
                        onEdit: (){
                          showDialog(
                              context: context,
                              builder: (context) => EditReplyDialog(
                                  reply: reply,
                                  onUpdateConfirmed: (newContent) async{
                                    await ReplyRepository().editReply(
                                        postId: reply.postId,
                                        replyId: reply.replyId,
                                        newContent: newContent,
                                    );
                                  },
                              ),
                          );
                        },
                        onDelete: (){
                          showDialog(
                              context: context,
                              builder: (context)=> DeleteReplyDialog(
                                  onDeleteConfirmed: () async{
                                    await ReplyRepository().deleteReply(
                                        postId: reply.postId,
                                        replyId: reply.replyId,
                                        userId: reply.userId,
                                    );
                                  },
                              ),
                          );
                        }
                    ),
                ],
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            reply.content,
            style: GoogleFonts.inter(
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}