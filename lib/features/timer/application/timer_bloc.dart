import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:practice_006/features/timer/domain/repositories/timer_repository.dart';

part 'timer_event.dart';
part 'timer_state.dart';

/// The TimerBloc class in Dart is responsible for managing timer events and states, utilizing a
/// TimerRepository for functionality like starting, ticking, pausing, and resetting timers.
class TimerBloc extends Bloc<TimerEvent, TimerState> {
  TimerBloc({required TimerRepository timerRepository})
      : _timerRepository = timerRepository,
        super(const TimerInitial(_duration)) {
    on<TimerStarted>(_onStarted);
    on<TimerTicked>(_onTicked);
    on<TimerPaused>(_onPaused);
    on<TimerReset>(_onReset);
    on<TimerLapPressed>(_onLapPressed);
    on<TimerTestAudio>(_onTestAudio);
  }

  final TimerRepository _timerRepository;
  final AudioPlayer _audioPlayer = AudioPlayer();
  AudioPlayer? _currentAudioPlayer; // Para rastrear el audio activo
  static const int _duration = 600;

  StreamSubscription<int>? _tickerSubscription;

  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    _audioPlayer.dispose();
    if (_currentAudioPlayer != null) {
      _currentAudioPlayer!.dispose();
    }
    return super.close();
  }

  void _onStarted(TimerStarted event, Emitter<TimerState> emit) {
    print('⏰ Iniciando temporizador...');
    
    // Si el estado actual es TimerPausedState, mantener los laps existentes
    if (state is TimerPausedState) {
      print('▶️ Reanudando desde pausa - manteniendo laps...');
      emit(TimerTicking(state.duration, state.initialDuration, state.laps));
      _tickerSubscription?.cancel();
      _tickerSubscription = _timerRepository
          .ticker()
          .listen((ticks) => add(TimerTicked(duration: state.duration - ticks)));
    } else {
      // Inicio normal
      emit(TimerTicking(event.duration, event.duration, const []));
      _tickerSubscription?.cancel();
      _tickerSubscription = _timerRepository
          .ticker()
          .listen((ticks) => add(TimerTicked(duration: event.duration - ticks)));
    }
  }

  void _onTicked(TimerTicked event, Emitter<TimerState> emit) {
    if (event.duration > 0) {
      emit(TimerTicking(event.duration, state.initialDuration, state.laps));
    } else {
      print('⏰ Temporizador terminado - reproduciendo audio...');
      emit(const TimerFinished());
      // Reproducir audio después de emitir el estado
      _playAudio();
    }
  }

  Future<void> _playAudio() async {
    try {
      print('🔊 Reproduciendo audio de finalización...');
      
      // Detener cualquier audio previo
      if (_currentAudioPlayer != null) {
        await _currentAudioPlayer!.stop();
        await _currentAudioPlayer!.dispose();
      }
      
      // Crear un nuevo AudioPlayer
      _currentAudioPlayer = AudioPlayer();
      
      // Configurar el reproductor
      await _currentAudioPlayer!.setVolume(1.0);
      await _currentAudioPlayer!.setPlayerMode(PlayerMode.mediaPlayer);
      
      // Reproducir el audio completo
      await _currentAudioPlayer!.play(AssetSource('audio/out.mp3'));
      print('✅ Audio de finalización reproducido');
      
    } catch (error) {
      print('❌ Error al reproducir audio: $error');
    }
  }

  void _onPaused(TimerPaused event, Emitter<TimerState> emit) {
    if (state is TimerTicking) {
      print('⏸️ Pausando temporizador - manteniendo laps...');
      _tickerSubscription?.pause();
      emit(TimerPausedState(state.duration, state.initialDuration, state.laps));
    }
  }

  void _onReset(TimerReset event, Emitter<TimerState> emit) {
    print('🔄 Reseteando temporizador - deteniendo audio inmediatamente...');
    
    // Detener el audio inmediatamente
    if (_currentAudioPlayer != null) {
      _currentAudioPlayer!.stop();
      _currentAudioPlayer!.dispose();
      _currentAudioPlayer = null;
    }
    
    _tickerSubscription?.cancel();
    emit(const TimerInitial(_duration));
  }

  void _onLapPressed(TimerLapPressed event, Emitter<TimerState> emit) {
    if (state is TimerTicking) {
      // Calcular el tiempo transcurrido (tiempo inicial - tiempo restante)
      final tiempoTranscurrido = state.initialDuration - state.duration;
      print('🏁 Registrando lap: $tiempoTranscurrido segundos transcurridos');
      final laps = [tiempoTranscurrido, ...state.laps];
      emit(TimerTicking(state.duration, state.initialDuration, laps));
    }
  }

  void _onTestAudio(TimerTestAudio event, Emitter<TimerState> emit) {
    // Método vacío - no se usa
  }
}
