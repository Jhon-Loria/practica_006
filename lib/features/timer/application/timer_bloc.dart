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
  static const int _duration = 600;

  StreamSubscription<int>? _tickerSubscription;

  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    _audioPlayer.dispose();
    return super.close();
  }

  void _onStarted(TimerStarted event, Emitter<TimerState> emit) {
    print('🎵 Iniciando temporizador...');
    
    // Solo reproducir audio si no está ya reproduciéndose o pausado
    if (_audioPlayer.state == PlayerState.stopped) {
      print('🎵 Reproduciendo audio desde el inicio...');
      _playAudio();
    } else if (_audioPlayer.state == PlayerState.paused) {
      print('▶️ Reanudando audio desde donde se pausó...');
      _audioPlayer.resume();
    }
    
    emit(TimerTicking(event.duration, event.duration, const []));
    _tickerSubscription?.cancel();
    _tickerSubscription = _timerRepository
        .ticker()
        .listen((ticks) => add(TimerTicked(duration: event.duration - ticks)));
  }

  void _onTicked(TimerTicked event, Emitter<TimerState> emit) {
    if (event.duration > 0) {
      emit(TimerTicking(event.duration, state.initialDuration, state.laps));
    } else {
      print('⏰ Temporizador terminado');
      emit(const TimerFinished());
    }
  }

  Future<void> _playAudio() async {
    try {
      print('🔊 Iniciando reproducción de audio...');
      
      // Detener cualquier audio que esté reproduciéndose
      await _audioPlayer.stop();
      print('🛑 Audio anterior detenido');
      
      // Configurar el volumen al máximo
      await _audioPlayer.setVolume(1.0);
      print('🔊 Volumen configurado al máximo');
      
      // Verificar que el archivo existe
      print('📁 Verificando archivo: audio/out.mp3');
      
      // Reproducir el audio
      await _audioPlayer.play(AssetSource('audio/out.mp3'));
      print('✅ Audio reproducido exitosamente');
      
      // Verificar el estado del reproductor
      final state = _audioPlayer.state;
      print('📊 Estado del reproductor: $state');
      
    } catch (error) {
      print('❌ Error al reproducir audio: $error');
      print('🔍 Tipo de error: ${error.runtimeType}');
      
      // Intentar con un enfoque alternativo
      try {
        print('🔄 Intentando método alternativo...');
        await _audioPlayer.play(AssetSource('audio/out.mp3'), volume: 1.0);
        print('✅ Audio reproducido con método alternativo');
      } catch (error2) {
        print('❌ Error en método alternativo: $error2');
        
        // Último intento con configuración diferente
        try {
          print('🔄 Último intento...');
          await _audioPlayer.setPlayerMode(PlayerMode.mediaPlayer);
          await _audioPlayer.play(AssetSource('audio/out.mp3'));
          print('✅ Audio reproducido con PlayerMode.mediaPlayer');
        } catch (error3) {
          print('❌ Error final: $error3');
        }
      }
    }
  }

  void _onPaused(TimerPaused event, Emitter<TimerState> emit) {
    if (state is TimerTicking) {
      print('⏸️ Pausando temporizador - pausando audio...');
      _audioPlayer.pause(); // Pausar el audio en lugar de detenerlo
      _tickerSubscription?.pause();
      emit(TimerInitial(state.duration));
    }
  }

  void _onReset(TimerReset event, Emitter<TimerState> emit) {
    print('🔄 Reseteando temporizador - deteniendo audio...');
    _audioPlayer.stop(); // Detener el audio cuando se resetea
    _tickerSubscription?.cancel();
    emit(const TimerInitial(_duration));
  }

  void _onLapPressed(TimerLapPressed event, Emitter<TimerState> emit) {
    if (state is TimerTicking) {
      final laps = [state.duration, ...state.laps];
      emit(TimerTicking(state.duration, state.initialDuration, laps));
    }
  }

  void _onTestAudio(TimerTestAudio event, Emitter<TimerState> emit) {
    print('🧪 Probando audio...');
    _playAudio();
  }
}
