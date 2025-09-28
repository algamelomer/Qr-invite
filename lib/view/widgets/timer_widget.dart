import 'dart:async';

import 'package:flutter/cupertino.dart';

import '../../utils/themes/fonts.dart';

class TimerWiget extends StatefulWidget {
 final Duration duration;
 final Function? onCompleted;
  const TimerWiget({super.key,required this.duration,this.onCompleted});

  @override
  State<TimerWiget> createState() => _TimerWigetState();
}

class _TimerWigetState extends State<TimerWiget> {
late int seconds;
late Timer timer;
@override
  void initState() {
    // TODO: implement initState
    super.initState();
     seconds=widget.duration.inSeconds;
   timer=Timer.periodic(const Duration(seconds: 1), (timer) {
    
  print(timer.tick);
  seconds--;
  setState(() {
    
  });
  if (seconds == 0) {
    print('Cancel timer');
    if(widget.onCompleted!=null) {
      widget.onCompleted!();
    }
    timer.cancel();
  }
});
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
        timer.cancel();

  }
  @override
  Widget build(BuildContext context) {
    return  Text('$seconds',                      style: almaraiBoldGray,
);
  }
}