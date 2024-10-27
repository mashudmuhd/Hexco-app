import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../../../../core/configs/style_manager/font_style.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<MediaItem> mediaItems = [
      MediaItem(type: 'image', url: 'https://images.squarespace-cdn.com/content/v1/5e6542d2ae16460bb741a9eb/04e380d2-9a01-4919-95ae-4632d80652ef/idea-example-1.png', description: 'This is an image'),
      MediaItem(type: 'video', url: 'https://www.youtube.com/watch?v=STnJa1HbjcU', description: 'This is a video'),
      MediaItem(type: 'image', url: 'https://www.slideteam.net/media/catalog/product/cache/1280x720/a/g/agropreneurship_agriculture_entrepreneurship_innovation_ppt_sample_st_ai_slide03.jpg', description: 'Another image'),
    ];

    return SizedBox(
      child: ListView.builder(
        itemCount: mediaItems.length,
        itemBuilder: (context, index) {
          final item = mediaItems[index];
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const CircleAvatar(child: Icon(Icons.person),),
                    const SizedBox(width: 10,),
                     Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("User@name",style:getRegularTextStyle(),),
                        Text("Justnow",style: getRegularTextStyle(),)
                      ],
                     )
                  ],
                ),
                SizedBox(height: 10,),
                Card(
                  color: Colors.white70,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.0),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(15.0),
                          child: item.type == 'image'
                              ? Image.network(
                                  item.url,
                                  fit: BoxFit.cover,
                                  height: 200,
                                  width: double.infinity,
                                )
                              : SizedBox(
                                height: 200,
                                width: double.infinity,
                                child: VideoPlayerWidget(url: item.url)),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            item.description,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                    
                      ],
                    ),
                  ),
                ),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.favorite_border_outlined,color: Colors.white,),
                          onPressed: () {},
                        ),
                        IconButton(
                          icon: const Icon(Icons.chat,color: Colors.white,),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Dummy model
class MediaItem {
  final String type;
  final String url;
  final String description;

  MediaItem({required this.type, required this.url, required this.description});
}

// Video Player Widget
class VideoPlayerWidget extends StatelessWidget {
  final String url;

  VideoPlayerWidget({required this.url});

  @override
  Widget build(BuildContext context) {
    final controller = VideoPlayerController.network(url);

    return FutureBuilder(
      future: controller.initialize(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return AspectRatio(
            aspectRatio: controller.value.aspectRatio,
            child: Stack(
              children: [
                VideoPlayer(controller),
                Center(
                  child: IconButton(
                    icon: Icon(
                      controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 40,
                    ),
                    onPressed: () {
                      controller.value.isPlaying ? controller.pause() : controller.play();
                    },
                  ),
                ),
              ],
            ),
          );
        } else {
          return Container(
            height: 200,
            color: Colors.black12,
            child: const Center(child: CircularProgressIndicator()),
          );
        }
      },
    );
  }
}
