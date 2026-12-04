export type SoundWaveform = OscillatorType;

export class SoundSynthesizer {
  private audioContext: AudioContext | null = null;
  private masterGain: GainNode | null = null;
  private masterVolume = 0.35;
  private muted = false;

  async unlock(): Promise<void> {
    if (typeof window === 'undefined') {
      return;
    }

    if (this.audioContext === null) {
      this.audioContext = new AudioContext();
      this.masterGain = this.audioContext.createGain();
      this.masterGain.gain.value = this.masterVolume;
      this.masterGain.connect(this.audioContext.destination);
    }

    if (this.audioContext.state === 'suspended') {
      await this.audioContext.resume();
    }
  }

  setVolume(volume: number): void {
    this.masterVolume = Math.max(0, Math.min(1, volume));

    if (this.masterGain !== null) {
      this.masterGain.gain.setTargetAtTime(
        this.muted ? 0 : this.masterVolume,
        this.audioContext?.currentTime ?? 0,
        0.03
      );
    }
  }

  setMuted(muted: boolean): void {
    this.muted = muted;

    if (this.masterGain !== null) {
      this.masterGain.gain.setTargetAtTime(
        muted ? 0 : this.masterVolume,
        this.audioContext?.currentTime ?? 0,
        0.03
      );
    }
  }

  get isMuted(): boolean {
    return this.muted;
  }

  playBuild(): void {
    this.playTone(520, 0.12, 'sine', 0.2, 760);
    this.playTone(780, 0.09, 'triangle', 0.1, 980, 0.04);
  }

  playShoot(): void {
    this.playTone(180, 0.07, 'square', 0.08, 90);
  }

  playHit(): void {
    this.playTone(130, 0.1, 'sawtooth', 0.12, 65);
  }

  playExplosion(): void {
    this.playTone(95, 0.35, 'sawtooth', 0.2, 28);
    this.playTone(55, 0.28, 'triangle', 0.15, 22, 0.03);
  }

  playWaveStart(): void {
    this.playTone(330, 0.18, 'sine', 0.16, 440);
    this.playTone(440, 0.2, 'sine', 0.16, 660, 0.16);
    this.playTone(660, 0.25, 'triangle', 0.14, 880, 0.32);
  }

  playVictory(): void {
    this.playTone(440, 0.18, 'sine', 0.16, 550);
    this.playTone(550, 0.18, 'sine', 0.16, 660, 0.18);
    this.playTone(660, 0.35, 'triangle', 0.18, 880, 0.36);
  }

  playDefeat(): void {
    this.playTone(300, 0.25, 'triangle', 0.17, 220);
    this.playTone(220, 0.35, 'sawtooth', 0.12, 110, 0.24);
  }

  dispose(): void {
    if (this.audioContext !== null) {
      void this.audioContext.close();
      this.audioContext = null;
      this.masterGain = null;
    }
  }

  private playTone(
    startFrequency: number,
    duration: number,
    waveform: SoundWaveform,
    volume: number,
    endFrequency: number,
    delay = 0
  ): void {
    if (
      this.audioContext === null ||
      this.masterGain === null ||
      this.muted
    ) {
      return;
    }

    const startTime = this.audioContext.currentTime + delay;
    const endTime = startTime + duration;

    const oscillator = this.audioContext.createOscillator();
    const gain = this.audioContext.createGain();

    oscillator.type = waveform;
    oscillator.frequency.setValueAtTime(startFrequency, startTime);
    oscillator.frequency.exponentialRampToValueAtTime(
      Math.max(1, endFrequency),
      endTime
    );

    gain.gain.setValueAtTime(0.0001, startTime);
    gain.gain.exponentialRampToValueAtTime(
      Math.max(0.0002, volume),
      startTime + Math.min(0.02, duration / 4)
    );
    gain.gain.exponentialRampToValueAtTime(0.0001, endTime);

    oscillator.connect(gain);
    gain.connect(this.masterGain);

    oscillator.start(startTime);
    oscillator.stop(endTime + 0.02);
  }
}
