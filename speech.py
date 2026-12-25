import sys, array, struct, audioop
import sherpa_onnx

ru = sherpa_onnx.OfflineRecognizer.from_nemo_ctc(
    model="giga/model.int8.onnx", tokens="giga/tokens.txt", num_threads=3)

def decode(rate, data):
    # Skip silent endpoints and trim long pauses before decoding.
    step = 2 * (rate // 50)
    active = [i for i in range(0, len(data), step)
              if audioop.rms(data[i:i+step], 2) >= 55]
    if len(active) < 5:
        return ""
    data = data[max(0,active[0]-12*step):active[-1]+16*step]
    samples = [v / 32768 for v in array.array("h", data)]
    stream = ru.create_stream()
    stream.accept_waveform(rate, samples)
    ru.decode_stream(stream)
    return " ".join(stream.result.text.lower().split())

if len(sys.argv)>1:
    sys.stdout.reconfigure(encoding="utf-8")
    import wave, time
    for name in sys.argv[1:]:
        with wave.open(name) as w:
            start=time.monotonic()
            print(name, decode(w.getframerate(), w.readframes(w.getnframes())), round(time.monotonic()-start,3))
else:
    sys.stdout.reconfigure(encoding="utf-8")
    pipe=sys.stdin.buffer
    while header := pipe.read(8):
        rate, size=struct.unpack("<II", header)
        print(decode(rate, pipe.read(size)), flush=True)

