import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/models/user_model.dart';
import 'package:jobstags/modules/groups/cubit/cubit.dart';
import 'package:jobstags/modules/groups/cubit/cubit.dart';
import 'package:jobstags/modules/tags/tag_related_data.dart';

import '../../models/tags_model.dart';
import 'create_new_tag.dart';

class AddTagToQuestions extends StatefulWidget {
  const AddTagToQuestions({
    super.key,
    this.typedTagName = '',
  });

  final String typedTagName;

  @override
  State<AddTagToQuestions> createState() => _AddTagToQuestionsState();
}

class _AddTagToQuestionsState extends State<AddTagToQuestions> {
  final _firestore = FirebaseFirestore.instance;
  final _scrollController = ScrollController();
  bool _isExpanded = false;
  FocusNode focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    final currentScroll = _scrollController.position.pixels;

    if (currentScroll > 0 && !_isExpanded) {
      setState(() {
        focusNode.canRequestFocus = true;
        _isExpanded = true;
      });
      print(currentScroll);
    } else if (currentScroll == 0 && _isExpanded) {
      setState(() {
        focusNode.canRequestFocus = true;
        _isExpanded = false;
      });
      print(currentScroll);
    }
  }

  List<TagsModel> tags = [];
  List<TagsModel> filteredTags = [];
  TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    if (widget.typedTagName.isNotEmpty) {
      searchController.text = widget.typedTagName;
    }
    // getAllTags(text: searchController.text);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StreamBuilder<QuerySnapshot>(
          stream: _firestore
              .collection('tags')
              .where('tagId',
                  isGreaterThanOrEqualTo:
                      '${searchController.text.toLowerCase()}')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              tags = [];
              filteredTags = [];
              snapshot.data!.docs.forEach((tag) {
                // users.add(UsersModel.fromJson(tag.data() as Map<String, dynamic>?));
                tags.add(
                    TagsModel.fromJson(tag.data() as Map<String, dynamic>?));
              });
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: _isExpanded
                    ? 0.7 * MediaQuery.of(context).size.height
                    : 300,
                child: BottomSheet(
                  enableDrag: false,
                  onClosing: () {},
                  builder: (context) {
                    if (searchController.text == '') {
                      return ListView.builder(
                        controller: _scrollController,
                        itemCount: tags.length,
                        shrinkWrap: true,
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, index) {
                          return InkWell(
                            onTap: () {
                              FocusScope.of(context).unfocus();
                              Navigator.of(context).pop();
                              GroupsCubit.get(context).selectTagsToAdd(
                                tags[index],
                                tags[index].tagId,
                              );
                            },
                            child: ListTile(
                              title: Text(
                                tags[index].tagId,
                                maxLines: 1,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              subtitle: Text(
                                tags[index].category,
                                maxLines: 1,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    } else {
                      filteredTags = tags
                          .where((tag) =>
                              tag.tagId.contains(searchController.text))
                          .toList();
                      return ListView.builder(
                        controller: _scrollController,
                        itemCount: tags.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          return InkWell(
                            onTap: () {
                              FocusScope.of(context).unfocus();
                              Navigator.of(context).pop();

                              GroupsCubit.get(context).selectTagsToAdd(
                                tags[index],
                                tags[index].tagId,
                              );
                            },
                            child: ListTile(
                              title: Text(
                                tags[index].tagId,
                                maxLines: 1,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              subtitle: Text(
                                tags[index].category,
                                maxLines: 1,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }
                  },
                ),
              );
            } else {
              return const Center(child: CircularProgressIndicator());
            }
          },
        ),
        Padding(
          padding: EdgeInsetsDirectional.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            clipBehavior: Clip.antiAliasWithSaveLayer,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.green,
                width: 1.5,
              ),
            ),
            child: TextFormField(
              focusNode: focusNode,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              enableInteractiveSelection: true,
              controller: searchController,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Tags ',
                suffixIcon: IconButton(
                  onPressed: () {
                    focusNode.unfocus();
                    Navigator.of(context).pop();
                    FocusScope.of(context).unfocus();
                    navigateTo(context, const CreateNewTag());
                  },
                  icon: const Icon(
                    Icons.add,
                    color: Colors.grey,
                  ),
                ),
                prefixIcon: IconButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(
                    Icons.close_outlined,
                    color: Colors.grey,
                  ),
                ),
              ),
              maxLines: 1,
              minLines: 1,
              onChanged: (val) {
                setState(() {
                  filteredTags = tags
                      .where((tag) => tag.tagId.contains(searchController.text))
                      .toList();
                });
                focusNode.canRequestFocus = true;
                focusNode.requestFocus();
              },
              onFieldSubmitted: (val) {
                setState(() {
                  filteredTags = tags
                      .where((tag) => tag.tagId.contains(searchController.text))
                      .toList();
                  focusNode.canRequestFocus = true;
                  focusNode.requestFocus();
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  void getAllTags({
    required String text,
  }) {
    _firestore
        .collection('tags')
        .where('tagId', isGreaterThanOrEqualTo: text)
        .snapshots()
        .listen((fetchedTags) {
      filteredTags = [];
      setState(() {
        fetchedTags.docs.forEach((fetchedTag) {
          filteredTags.add(TagsModel.fromJson(fetchedTag.data()));
        });
      });
    });
  }
}
