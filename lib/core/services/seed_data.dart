import '../models/instrument_model.dart';
import '../models/song_model.dart';
import '../models/pattern_model.dart';
import '../models/grid_block_model.dart';

class SeedData {
  static List<InstrumentModel> get instruments => const [
        InstrumentModel(
          id: 'dholak',
          name: 'Dholak',
          iconName: 'drum',
          order: 1,
          category: 'Indian Folk & Classical',
          description: 'Traditional Indian two-headed hand drum used in Lavani, Folk, and Ghazals.',
        ),
        InstrumentModel(
          id: 'tabla',
          name: 'Tabla',
          iconName: 'music',
          order: 2,
          category: 'Indian Classical',
          description: 'Pair of twin hand drums of classical North Indian percussion.',
        ),
        InstrumentModel(
          id: 'octapad',
          name: 'Octapad',
          iconName: 'sliders',
          order: 3,
          category: 'Digital Percussion',
          description: 'Roland Octapad electronic percussion pad used in live band performances.',
        ),
        InstrumentModel(
          id: 'congo',
          name: 'Congo / Bongo',
          iconName: 'layer-group',
          order: 4,
          category: 'Latin & Afro-Cuban',
          description: 'Tall, narrow, single-headed Latin American drum set.',
        ),
        InstrumentModel(
          id: 'tasha',
          name: 'Tasha & Dhol',
          iconName: 'bolt',
          order: 5,
          category: 'Maharashtrian Festival',
          description: 'High-energy brass drum and big bass dhol for festive processions.',
        ),
      ];

  static List<SongModel> get initialSongs => [
        // 1. राजसा जवळी जरा बसा (Dholak)
        SongModel(
          id: 'song_rajsa',
          title: 'राजसा जवळी जरा बसा',
          instrumentId: 'dholak',
          tempoBpm: 120,
          scale: 'D',
          audioTrackUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
          notes: 'प्रसिद्ध लावणी | धोलक ठेका वPickup उत्तारासह',
          patterns: const [
            PatternModel(
              id: 'p1',
              name: 'Pattern 01 (धोलकी ठेका)',
              bolText: 'धा धी धाधा तीं | ता तीं धाधा धीं',
              description: 'मुख्य मुकडा व अंतरा ठेका (Keherwa 8 Beat)',
            ),
            PatternModel(
              id: 'p2',
              name: 'Pattern 02 (लगगी / जलद ठेका)',
              bolText: 'धाता ताता ताता | धाता तीट ताती धाती',
              description: 'फास्ट व्हरायटी लगगी',
            ),
            PatternModel(
              id: 'p3',
              name: 'Pattern 03 (ताकीट डता variant)',
              bolText: 'ताकीट डता sधा तीट | धाधा तीं ताती',
              description: 'उत्तरापूर्वीचा व्हेरियंट',
            ),
          ],
          notationGrid: const [
            // Pick Up bar
            GridBlockModel(
              id: 'b1',
              blockIndex: 1,
              beatCount: 8,
              isPickup: true,
              pickupText: 'ताता ताता ताता धाता तात s',
              sectionMarker: 'Pick Up',
            ),
            // M1 (Mukhda 1)
            GridBlockModel(
              id: 'b2',
              blockIndex: 2,
              beatCount: 8,
              patternId: 'p1',
              sectionMarker: 'M1',
            ),
            GridBlockModel(
              id: 'b3',
              blockIndex: 3,
              beatCount: 8,
              isRepeatPrevious: true, // renders %
            ),
            GridBlockModel(
              id: 'b4',
              blockIndex: 4,
              beatCount: 8,
              patternId: 'p1',
            ),
            GridBlockModel(
              id: 'b5',
              blockIndex: 5,
              beatCount: 13,
              patternId: 'p3',
              customText: 'ताकीट डता sधा तीट',
            ),
            // M2 (Mukhda repeat / transition)
            GridBlockModel(
              id: 'b6',
              blockIndex: 6,
              beatCount: 8,
              patternId: 'p1',
              sectionMarker: 'M2',
            ),
            GridBlockModel(
              id: 'b7',
              blockIndex: 7,
              beatCount: 8,
              isRepeatPrevious: true,
            ),
            GridBlockModel(
              id: 'b8',
              blockIndex: 8,
              beatCount: 16,
              patternId: 'p2',
              sectionMarker: 'S1',
              customText: 'उत्तरण (Antara 1 Start)',
            ),
            GridBlockModel(
              id: 'b9',
              blockIndex: 9,
              beatCount: 8,
              isRepeatPrevious: true,
            ),
            GridBlockModel(
              id: 'b10',
              blockIndex: 10,
              beatCount: 58,
              patternId: 'p1',
              sectionMarker: 'S2',
              customText: 'शेवटी ०६ बार नंतर थांबणे',
              isStop: true,
            ),
          ],
        ),

        // 2. बहरला मधुमास (Dholak / Octapad)
        SongModel(
          id: 'song_baharla',
          title: 'बहरला मधुमास नवा',
          instrumentId: 'octapad',
          tempoBpm: 128,
          scale: 'C#',
          audioTrackUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
          notes: 'मराठी चित्रपट गाणे | फास्ट ठेका व इलेक्ट्रॉनिक पॅच',
          patterns: const [
            PatternModel(
              id: 'bp1',
              name: 'Pattern 01 (Octapad Kit 04)',
              bolText: 'धा गे ना तीं | ता गे ना धीं',
              description: '8 beat Electro Keherwa',
            ),
            PatternModel(
              id: 'bp2',
              name: 'Pattern 02 (Fill In / Pickup)',
              bolText: 'ताकीट ताकीट धाधा तीट | धा s',
              description: 'फास्ट ब्रेक फिलर',
            ),
          ],
          notationGrid: const [
            GridBlockModel(
              id: 'bb1',
              blockIndex: 1,
              beatCount: 8,
              isPickup: true,
              pickupText: 'Pick Up (धाता तात)',
              sectionMarker: 'Intro',
            ),
            GridBlockModel(
              id: 'bb2',
              blockIndex: 2,
              beatCount: 8,
              patternId: 'bp1',
              sectionMarker: 'M1',
            ),
            GridBlockModel(
              id: 'bb3',
              blockIndex: 3,
              beatCount: 8,
              isRepeatPrevious: true,
            ),
            GridBlockModel(
              id: 'bb4',
              blockIndex: 4,
              beatCount: 8,
              patternId: 'bp2',
              customText: 'Break / Fill In',
            ),
            GridBlockModel(
              id: 'bb5',
              blockIndex: 5,
              beatCount: 16,
              patternId: 'bp1',
              sectionMarker: 'S1',
            ),
            GridBlockModel(
              id: 'bb6',
              blockIndex: 6,
              beatCount: 8,
              isRepeatPrevious: true,
              sectionMarker: 'Fade Out',
            ),
          ],
        ),

        // 3. देवश्री गणेशा (Tasha & Dhol)
        SongModel(
          id: 'song_deva',
          title: 'देवश्री गणेशा',
          instrumentId: 'tasha',
          tempoBpm: 140,
          scale: 'D#',
          audioTrackUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
          notes: 'हाय-एनर्जी गणेश उत्सव ताशा-ढोल रिदम',
          patterns: const [
            PatternModel(
              id: 'tp1',
              name: 'Pattern 01 (पुणेरी ताशा)',
              bolText: 'ता ता ताकीट ता | धा धा धिन्ना ता',
            ),
            PatternModel(
              id: 'tp2',
              name: 'Pattern 02 (कडक ताशा रोल)',
              bolText: 'ताकीट ताकीट ताकीट ताकीट | ता s s s',
            ),
          ],
          notationGrid: const [
            GridBlockModel(
              id: 'tb1',
              blockIndex: 1,
              beatCount: 16,
              patternId: 'tp1',
              sectionMarker: 'Intro Roll',
            ),
            GridBlockModel(
              id: 'tb2',
              blockIndex: 2,
              beatCount: 16,
              isRepeatPrevious: true,
            ),
            GridBlockModel(
              id: 'tb3',
              blockIndex: 3,
              beatCount: 8,
              patternId: 'tp2',
              sectionMarker: 'High Octave',
              customText: 'ताशा कडक ठेका',
            ),
            GridBlockModel(
              id: 'tb4',
              blockIndex: 4,
              beatCount: 8,
              isStop: true,
              customText: 'अचानक समेवर थांबणे (Stop)',
            ),
          ],
        ),

        // 4. क्लासिक ताल केहरवा (Tabla)
        SongModel(
          id: 'song_tabla_keherwa',
          title: 'ताल केहरवा व प्रकार',
          instrumentId: 'tabla',
          tempoBpm: 110,
          scale: 'C',
          audioTrackUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
          notes: 'शास्त्रीय व सुगम संगीत ताल केहरवा (८ मात्रा)',
          patterns: const [
            PatternModel(
              id: 'tab_p1',
              name: 'मूल ठेका (8 मात्रा)',
              bolText: 'धा गे ना ती | ता के ना धी',
            ),
            PatternModel(
              id: 'tab_p2',
              name: 'उठाव / तिहाई',
              bolText: 'धाती धाती धा s | धाती धाती धा s | धाती धाती धा',
            ),
          ],
          notationGrid: const [
            GridBlockModel(
              id: 'tab_b1',
              blockIndex: 1,
              beatCount: 8,
              patternId: 'tab_p1',
              sectionMarker: 'M1',
            ),
            GridBlockModel(
              id: 'tab_b2',
              blockIndex: 2,
              beatCount: 8,
              isRepeatPrevious: true,
            ),
            GridBlockModel(
              id: 'tab_b3',
              blockIndex: 3,
              beatCount: 8,
              patternId: 'tab_p2',
              sectionMarker: 'Tihai',
              customText: 'तिहाई समेवर समाप्त',
            ),
          ],
        ),

        // 5. कंगो सोका व दादरा (Congo)
        SongModel(
          id: 'song_congo_soca',
          title: 'कंगो सोका व दादरा व्हेरियंट',
          instrumentId: 'congo',
          tempoBpm: 116,
          scale: 'F',
          audioTrackUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3',
          notes: 'लाइव्ह बँड कंगो रिदम पॅटर्न',
          patterns: const [
            PatternModel(
              id: 'cp1',
              name: 'Congo Soca Beat',
              bolText: 'Slap-Open-Mute-Open | Heel-Toe-Slap-Open',
            ),
          ],
          notationGrid: const [
            GridBlockModel(
              id: 'cb1',
              blockIndex: 1,
              beatCount: 8,
              patternId: 'cp1',
              sectionMarker: 'Groove 1',
            ),
            GridBlockModel(
              id: 'cb2',
              blockIndex: 2,
              beatCount: 8,
              isRepeatPrevious: true,
            ),
          ],
        ),
      ];
}
