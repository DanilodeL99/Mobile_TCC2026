import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../cores.dart';

class PlayerTrailer extends StatefulWidget {
  final String? caminho; // "assets/videos/trailer.mp4" ou uma URL https://
  const PlayerTrailer({super.key, required this.caminho});

  @override
  State<PlayerTrailer> createState() => _PlayerTrailerState();
}

class _PlayerTrailerState extends State<PlayerTrailer> {
  VideoPlayerController? _controller;
  bool _erro = false;

  @override
  void initState() {
    super.initState();
    final caminho = widget.caminho;
    if (caminho == null) {
      _erro = true;
      return;
    }

    final controller = caminho.startsWith('http')
        ? VideoPlayerController.networkUrl(Uri.parse(caminho))
        : VideoPlayerController.asset(caminho);
    _controller = controller;

    controller.addListener(() {
      if (mounted) setState(() {});
    });

    controller.initialize().then((_) {
      if (mounted) setState(() {});
    }).catchError((_) {
      if (mounted) {
        setState(() {
          _erro = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    // sem vídeo ou deu erro ao carregar
    if (_erro || controller == null) {
      return Container(
        height: 200,
        color: Cores.tinta,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(20),
        child: Text(
          'Coloque o vídeo em assets/videos/ e o caminho no dados.json',
          textAlign: TextAlign.center,
          style: Fontes.tecnico(12, cor: Colors.white),
        ),
      );
    }

    // carregando
    if (!controller.value.isInitialized) {
      return Container(
        height: 200,
        color: Cores.tinta,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(color: Cores.acento),
      );
    }

    final tocando = controller.value.isPlaying;

    return AspectRatio(
      aspectRatio: controller.value.aspectRatio,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          VideoPlayer(controller),
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (tocando) {
                  controller.pause();
                } else {
                  controller.play();
                }
              },
              child: Center(
                child: AnimatedOpacity(
                  opacity: tocando ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0x99000000),
                      shape: BoxShape.circle,
                      border: Border.all(color: Cores.acento, width: 2),
                    ),
                    child: const Icon(Icons.play_arrow,
                        size: 36, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
          VideoProgressIndicator(
            controller,
            allowScrubbing: true,
            colors: const VideoProgressColors(
              playedColor: Cores.acento,
              bufferedColor: Colors.white38,
              backgroundColor: Colors.black26,
            ),
          ),
        ],
      ),
    );
  }
}