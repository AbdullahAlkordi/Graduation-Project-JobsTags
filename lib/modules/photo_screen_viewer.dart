import 'package:flutter/material.dart';
// import 'package:flutter_file_downloader/flutter_file_downloader.dart';
import 'package:photo_view/photo_view.dart';

class PhotoScreenViewer extends StatefulWidget {
  const PhotoScreenViewer({super.key, required this.image});

  final String image;

  @override
  State<PhotoScreenViewer> createState() => _PhotoScreenViewerState();
}

class _PhotoScreenViewerState extends State<PhotoScreenViewer> {
  double? _progress;
  int? downloadID;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: const Icon(Icons.arrow_back_ios_new),
        ),
        actions: [
          _progress == null
              ? IconButton(
                  onPressed: () {
                    // FileDownloader.downloadFile(
                    //   url: widget.image,
                    //   downloadDestination: DownloadDestinations.publicDownloads,
                    //   onProgress: (name, progress) {
                    //     setState(() {
                    //       _progress = progress;
                    //     });
                    //   },
                    //   onDownloadRequestIdReceived: (int t) {
                    //     downloadID = t;
                    //   },
                    //   onDownloadError: (error) {
                    //     if (downloadID != null) {
                    //       showDialog(
                    //           context: context,
                    //           builder: (context) => AlertDialog(
                    //                 icon: const Icon(
                    //                   Icons.error_outline,
                    //                   color: Colors.red,
                    //                 ),
                    //                 title: const Text(
                    //                   'Something Went Wrong !!',
                    //                   style: TextStyle(
                    //                     color: Colors.red,
                    //                   ),
                    //                   textAlign: TextAlign.center,
                    //                 ),
                    //                 content: Text(error.toString()),
                    //               ));
                    //       setState(() {
                    //         _progress = null;
                    //         downloadID = null;
                    //       });
                    //     }
                    //   },
                    //   notificationType: NotificationType.all,
                    //   onDownloadCompleted: (path) {
                    //     setState(() {
                    //       _progress = null;
                    //     });
                    //   },
                    // ).timeout(
                    //   const Duration(
                    //     seconds: 15,
                    //   ),
                    //   onTimeout: () {
                    //     setState(() {
                    //       _progress = null;
                    //       FileDownloader.cancelDownload(downloadID!);
                    //       downloadID = null;
                    //     });
                    //     if (_progress == null) {
                    //       showDialog(
                    //           context: context,
                    //           builder: (context) => const AlertDialog(
                    //                 icon: Icon(
                    //                   Icons.error_outline,
                    //                   color: Colors.red,
                    //                 ),
                    //                 title: Text(
                    //                   'Something Went Wrong !!',
                    //                   style: TextStyle(
                    //                     color: Colors.red,
                    //                   ),
                    //                 ),
                    //                 content: Text(
                    //                   'Your Connection Had TimeOut !! ',
                    //                   textAlign: TextAlign.center,
                    //                 ),
                    //               ));
                    //     }
                    //     return null;
                    //   },
                    // );
                  },
                  icon: const Icon(Icons.download),
                )
              : IconButton(
                  onPressed: () {
                    //FileDownloader.cancelDownload(downloadID!);
                  },
                  icon: const Icon(Icons.close_outlined),
                ),
          const SizedBox(width: 10),
        ],
        bottom: _progress != null
            ? PreferredSize(
                preferredSize: Size(MediaQuery.of(context).size.width, 3.0),
                child: const LinearProgressIndicator(),
              )
            : null,
      ),
      body: PhotoView(
        imageProvider: NetworkImage(widget.image),
        enableRotation: false,
        maxScale: MediaQuery.of(context).size.longestSide,
      ),
    );
  }
}

/*
SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: InteractiveViewer(
                  child: CachedNetworkImage(
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.contain,
                    imageUrl: image,
                    placeholder: (context, url) => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
 */
