import 'dart:async';

import 'package:consult_me/core/navigation/navigation_service.dart';
import 'package:consult_me/patient/doctors/presentation/view/screens/doctor_rating.dart';
import 'package:consult_me/patient/home/presentation/views/screens/home/data/model/get_doctor_model_pationt.dart';
import 'package:flutter/material.dart';
import 'dart:developer';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:consult_me/features/call/presentation/cubit/call_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/Network/local/secure_storage.dart';
import '../../data/models/my_call_model.dart';

class CountdownTimer extends StatefulWidget {
  final int? initialSeconds;
  final VoidCallback onTimerEnd;

  const CountdownTimer({
    super.key,
    required this.initialSeconds,
    required this.onTimerEnd,
  });

  @override
  State<CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer> {
  late int _secondsLeft;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.initialSeconds ?? 0;
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant CountdownTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSeconds != widget.initialSeconds) {
      _secondsLeft = widget.initialSeconds ?? 0;
      _resetTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    if (_secondsLeft <= 0) {
      widget.onTimerEnd();
      return;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsLeft > 0) {
          _secondsLeft--;
        } else {
          timer.cancel();
          widget.onTimerEnd();
        }
      });
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    _startTimer();
  }

  String _formatDuration(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer, color: Colors.white, size: 18),
          const SizedBox(width: 6),
          Text(
            _formatDuration(_secondsLeft),
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

const appId = "c74d620ba147479ea30543c30b9dc1c6";

class Video extends StatefulWidget {
  final MyCallModel call;

  const Video({super.key, required this.call});

  @override
  State<Video> createState() => _VideoState();
}

class _VideoState extends State<Video> {
  Set<int> _remoteUids = {};
  bool _localUserJoined = false;
  late RtcEngine _engine;
  bool _callEnded = false;
  int? _currentUid; // Store the current user's UID

  @override
  void initState() {
    super.initState();
  }

  @override
  Future<void> didChangeDependencies() async {
    await _initAgora();
    super.didChangeDependencies();
  }

  Future<void> _initAgora() async {
    // Request permissions
    await [Permission.microphone, Permission.camera].request();

    // Create and initialize engine
    _engine = createAgoraRtcEngine();
    await _engine.initialize(const RtcEngineContext(appId: appId));

    // Get current user ID
    String? currentUserId = await SharedPreferencesService.read(
      SharedPreferencesService.idpationt,
    );
    _currentUid = currentUserId?.toInt() ?? widget.call.doctorId!;

    log("Token: ${widget.call.agoraToken}");
    log("Channel: ${widget.call.channelName}");
    log("Current UID: $_currentUid");

    // Register event handlers
    _engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          debugPrint("✅ Successfully joined channel: ${connection.channelId}");
          debugPrint("✅ Local UID: ${connection.localUid}");
          setState(() {
            _localUserJoined = true;
          });
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          debugPrint("🟢 Remote user joined: $remoteUid");
          setState(() {
            _remoteUids.add(remoteUid);
          });
        },
        onUserOffline: (connection, remoteUid, reason) {
          debugPrint("🔴 Remote user left: $remoteUid, reason: $reason");
          setState(() {
            _remoteUids.remove(remoteUid);
          });
        },
        onError: (ErrorCodeType err, String msg) {
          debugPrint("❌ Agora Error: $err - $msg");
        },
        onConnectionStateChanged: (connection, state, reason) {
          debugPrint("🔄 Connection state changed: $state, reason: $reason");
        },
        onRtcStats: (connection, stats) {
          // Optional: Log connection stats for debugging
          debugPrint("📊 Users in channel: ${stats.userCount}");
        },
      ),
    );

    // Enable video
    await _engine.enableVideo();
    await _engine.startPreview();

    // Validate call data before joining
    if (widget.call.agoraToken == null || widget.call.agoraToken!.isEmpty) {
      debugPrint("❌ Error: Agora token is null or empty");
      return;
    }

    if (widget.call.channelName == null || widget.call.channelName!.isEmpty) {
      debugPrint("❌ Error: Channel name is null or empty");
      return;
    }

    try {
      // Join channel with proper token and channel name from call data
      await _engine.joinChannel(
        token: widget.call.agoraToken!,
        // Use actual token from call data
        channelId: widget.call.channelName!,
        // Use actual channel name from call data
        uid: _currentUid!,
        // Use the determined UID
        options: const ChannelMediaOptions(
          // Ensure both users can publish and subscribe
          publishCameraTrack: true,
          publishMicrophoneTrack: true,
          autoSubscribeAudio: true,
          autoSubscribeVideo: true,
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
        ),
      );

      debugPrint("✅ Join channel request sent successfully");
    } catch (e) {
      debugPrint("❌ Error joining channel: $e");
    }
  }

  // Calculate initial seconds for countdown
  int? _calculateInitialSeconds() {
    DateTime nowUtc = DateTime.now().toUtc();
    DateTime? endUtc = widget.call.endedAt?.toUtc();

    if (endUtc == null &&
        widget.call.startedAt != null &&
        widget.call.durationInMinutes != null) {
      endUtc = widget.call.startedAt!.toUtc().add(
        Duration(minutes: widget.call.durationInMinutes!),
      );
    }

    if (endUtc == null) {
      return (widget.call.durationInMinutes ?? 0) * 60;
    }

    return endUtc.difference(nowUtc).inSeconds;
  }

  void _endCall() {
    if (!_callEnded) {
      debugPrint("🔚 Ending call...");
      setState(() {
        _callEnded = true;
        _localUserJoined = false;
        _remoteUids.clear();
      });

      // Trigger business logic
      GetIt.instance<CallCubit>().endCall(id: widget.call.id!);

      // Leave Agora channel
      _engine.leaveChannel().catchError((err) {
        debugPrint("❌ Error leaving channel: $err");
      });
    }
  }

  @override
  void dispose() {
    _dispose();
    super.dispose();
  }

  Future<void> _dispose() async {
    try {
      await _engine.leaveChannel();
      await _engine.release();
      debugPrint("✅ Agora engine disposed successfully");
    } catch (e) {
      debugPrint("❌ Error disposing engine: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    log("CALL DATA: ${widget.call.toString()}", name: "VIDEO DATA");
    log("Remote UIDs: $_remoteUids", name: "REMOTE USERS");
    log("Local user joined: $_localUserJoined", name: "LOCAL STATUS");

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.5),
      body: Stack(
        children: [
          // 📹 Remote Video Background
          Positioned.fill(child: _remoteVideo()),

          // 🕒 Countdown Timer (isolated rebuilds)
          if (!_callEnded)
            Positioned(
              top: 40,
              left: 20,
              child: CountdownTimer(
                initialSeconds: _calculateInitialSeconds(),
                onTimerEnd: _endCall,
              ),
            ),

          // Debug info (remove in production)
          if (!_callEnded)
            Positioned(
              top: 100,
              left: 20,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Local: ${_localUserJoined ? "✅" : "❌"}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    Text(
                      'Remote UIDs: ${_remoteUids.toList()}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    Text(
                      'Channel: ${widget.call.channelName ?? "NULL"}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    Text(
                      'My UID: $_currentUid',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),

          // 📷 Local Video Preview (Top-Right)
          if (!_callEnded)
            Positioned(
              top: 40,
              right: 16,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 100,
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child:
                      _localUserJoined
                          ? AgoraVideoView(
                            controller: VideoViewController(
                              rtcEngine: _engine,
                              canvas: const VideoCanvas(
                                uid: 0,
                              ), // 0 represents local user
                            ),
                          )
                          : const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                ),
              ),
            ),

          // 📞 End Call Button (Center Bottom)
          if (!_callEnded)
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: _endCall,
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.call_end,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),

          // 🛑 Call Ended Overlay
          if (_callEnded)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'انتهت المكالمة',
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                  const SizedBox(height: 40),
                  GestureDetector(
                    onTap: () async {
                      if(await SharedPreferencesService.read(SharedPreferencesService.idpationt) == widget.call.patientId.toString()) {
                        NavigationService.pushReplacement(
                        DoctorRating(
                          doctor: DoctorModel(
                            id: widget.call.doctorId ?? 0,
                            name: "",
                            email: "",
                            doctorImage: widget.call.doctorImage ?? "",
                            doctorCertificate: "",
                            phone: "",
                            nationalID: "",
                            specialization: "",
                            examPrice: 0,
                            doctorPercentage: 0,
                            yearsOfExperience: 0,
                            profileInfo: "",
                            gender: "",
                          ),
                        ),
                      );
                      }else{
                        NavigationService.pop();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: const BoxDecoration(
                        color: Colors.grey,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Display remote video or waiting message
  Widget _remoteVideo() {
    if (_remoteUids.isNotEmpty && !_callEnded) {
      return AgoraVideoView(
        controller: VideoViewController.remote(
          rtcEngine: _engine,
          canvas: VideoCanvas(uid: _remoteUids.first),
          connection: RtcConnection(
            channelId: widget.call.channelName!, // Use actual channel name
          ),
        ),
      );
    } else {
      return Center(
        child: Text(
          _callEnded ? '' : 'Please wait for remote user to join',
          style: const TextStyle(color: Colors.white, fontSize: 16),
          textAlign: TextAlign.center,
        ),
      );
    }
  }
}

extension IdExtension on String {
  int? toInt() {
    try {
      return int.parse(this);
    } catch (e) {
      debugPrint("❌ Error parsing string to int: $e");
      return null;
    }
  }
}
