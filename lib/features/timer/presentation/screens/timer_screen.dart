import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practice_006/features/timer/application/timer_bloc.dart';
import 'package:practice_006/features/timer/data/repositories/timer_repository_impl.dart';
import 'package:practice_006/features/timer/domain/entities/ticker.dart';
import 'package:practice_006/features/timer/presentation/widgets/actions_buttons.dart';
import 'package:practice_006/features/timer/presentation/widgets/background.dart';

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TimerBloc(
        timerRepository: TimerRepositoryImpl(
          const Ticker(),
        ),
      ),
      child: const _TimerView(),
    );
  }
}

class _TimerView extends StatelessWidget {
  const _TimerView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Background(),
          Positioned.fill(
            child: SafeArea(
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                  Padding(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).orientation == Orientation.portrait ? 80.0 : 40.0,
                      bottom: 20.0,
                    ),
                    child: Center(
                      child: BlocBuilder<TimerBloc, TimerState>(
                        builder: (context, state) {
                          final String minutesStr = ((state.duration / 60) % 60)
                              .floor()
                              .toString()
                              .padLeft(2, '0');
                          final String secondsStr = (state.duration % 60)
                              .floor()
                              .toString()
                              .padLeft(2, '0');
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: MediaQuery.of(context).orientation == Orientation.portrait ? 300 : 250,
                                height: MediaQuery.of(context).orientation == Orientation.portrait ? 300 : 250,
                                child: CircularProgressIndicator(
                                  value: state.initialDuration > 0
                                      ? state.duration / state.initialDuration
                                      : 1.0,
                                  strokeWidth: 10,
                                  backgroundColor: Colors.grey.shade300,
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  if (state is TimerInitial) {
                                    _showDurationDialog(context, state.duration);
                                  }
                                },
                                child: Text(
                                  '$minutesStr:$secondsStr',
                                  style: TextStyle(
                                    fontSize: MediaQuery.of(context).orientation == Orientation.portrait ? 70 : 60,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    shadows: const [
                                      Shadow(
                                        offset: Offset(2, 2),
                                        blurRadius: 4,
                                        color: Colors.black54,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).orientation == Orientation.portrait ? 60.0 : 30.0,
                  ), // Espacio entre círculo y botones
                  const ActionsButtons(),
                  const _LapsView(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDurationDialog(BuildContext context, int currentDuration) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return BlocProvider.value(
          value: BlocProvider.of<TimerBloc>(context),
          child: Builder(builder: (context) {
            return AlertDialog(
              title: const Text('Set Duration (in minutes)'),
              content: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.3,
                  maxWidth: MediaQuery.of(context).size.width * 0.8,
                ),
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: 'Enter duration in minutes',
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    final newDuration = int.tryParse(controller.text);
                    if (newDuration != null) {
                      context
                          .read<TimerBloc>()
                          .add(TimerStarted(duration: newDuration * 60));
                      Navigator.of(context).pop();
                    }
                  },
                  child: const Text('Start'),
                ),
              ],
            );
          }),
        );
      },
    );
  }
}

class _LapsView extends StatelessWidget {
  const _LapsView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimerBloc, TimerState>(
      builder: (context, state) {
        if ((state is! TimerTicking && state is! TimerPausedState) || state.laps.isEmpty) {
          return const SizedBox.shrink();
        }
        return Container(
          height: 200,
          margin: const EdgeInsets.all(16),
          child: ListView.builder(
            itemCount: state.laps.length,
            itemBuilder: (context, index) {
              final duration = state.laps[index];
              final minutesStr = ((duration / 60) % 60)
                  .floor()
                  .toString()
                  .padLeft(2, '0');
              final secondsStr =
                  (duration % 60).floor().toString().padLeft(2, '0');
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue,
                    child: Text('${state.laps.length - index}'),
                  ),
                  title: Text('Lap ${state.laps.length - index}'),
                  subtitle: Text('Tiempo transcurrido'),
                  trailing: Text(
                    '$minutesStr:$secondsStr',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
