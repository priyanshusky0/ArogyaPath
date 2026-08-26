import 'package:flutter/material.dart';

import '../models/awareness_topic.dart';
import '../models/service_category.dart';

/// Health awareness content.
///
/// The eight topics follow the journey a person actually takes: general
/// prevention, then — for anyone who needs it — understanding HIV, avoiding
/// it, recognising it, testing, what a positive result means, treatment, and
/// finally where to get human help. Each topic ends by pointing at a van that
/// can do something about it.
///
/// The medical content follows NACO and WHO guidance. Treat it as content to
/// be reviewed by a clinician before launch, not as a substitute for one.
class MockAwareness {
  const MockAwareness._();

  static List<AwarenessTopic> all() => List.unmodifiable(_topics);

  static AwarenessTopic? byId(String id) {
    for (final topic in _topics) {
      if (topic.id == id) return topic;
    }
    return null;
  }

  /// The HIV-specific steps, used by the information centre.
  static List<AwarenessTopic> hivJourney() =>
      _topics.where((t) => t.step >= 2).toList();

  static const List<AwarenessTopic> _topics = [
    // ------------------------------------------------------------------ 1
    AwarenessTopic(
      id: 'everyday-health',
      step: 1,
      title: 'Everyday health',
      summary: 'Small habits that keep you out of a hospital.',
      icon: Icons.eco_rounded,
      action: 'Find a check-up van near me',
      linkedCategory: ServiceCategory.generalCheckup,
      sections: [
        AwarenessSection(
          heading: 'Every day',
          points: [
            'Drink clean water. Boil or filter it if you are unsure.',
            'Wash hands with soap before eating and after using a toilet.',
            'Eat something green and something protein-rich each day.',
            'Walk for 30 minutes. It lowers blood pressure and blood sugar.',
            'Sleep seven hours. Poor sleep weakens everything else.',
          ],
        ),
        AwarenessSection(
          heading: 'Get checked once a year',
          points: [
            'Blood pressure: high BP has no symptoms until it does damage.',
            'Blood sugar: especially after 30, or if diabetes runs in family.',
            'Haemoglobin: low iron is very common and easily treated.',
            'Eyes and teeth: both are cheap to fix early, expensive later.',
          ],
          note:
              'Mobile healthcare vans do all of these free. You do not need an '
              'appointment or a referral.',
        ),
        AwarenessSection(
          heading: 'See someone sooner if',
          points: [
            'A cough lasts more than two weeks.',
            'You lose weight without trying.',
            'A fever keeps coming back.',
            'A wound is not healing.',
          ],
        ),
      ],
    ),

    // ------------------------------------------------------------------ 2
    AwarenessTopic(
      id: 'learn-hiv',
      step: 2,
      title: 'Learn about HIV/AIDS',
      summary: 'What it is, how it spreads, and what simply is not true.',
      icon: Icons.info_rounded,
      isSensitive: true,
      action: 'Find a testing van near me',
      linkedCategory: ServiceCategory.hivTesting,
      sections: [
        AwarenessSection(
          heading: 'What HIV is',
          points: [
            'HIV is a virus that weakens the immune system over time.',
            'AIDS is the late stage that can develop if HIV is left untreated.',
            'With treatment, most people with HIV never develop AIDS.',
            'People on treatment live a normal lifespan and work normally.',
          ],
        ),
        AwarenessSection(
          heading: 'How it spreads',
          points: [
            'Sex without a condom with someone who has untreated HIV.',
            'Sharing needles, syringes or injecting equipment.',
            'From mother to baby in pregnancy, birth or breastfeeding, '
                'preventable with treatment.',
            'Transfusion of unscreened blood, which is now rare in India.',
          ],
        ),
        AwarenessSection(
          heading: 'How it does not spread',
          points: [
            'Hugging, shaking hands or sitting together.',
            'Sharing food, plates, cups or a water bottle.',
            'Using the same toilet.',
            'Mosquito bites.',
            'Coughing, sneezing, sweat or tears.',
          ],
          note:
              'You cannot get HIV from ordinary contact. Nobody needs to be '
              'excluded from a home, a school or a workplace.',
        ),
      ],
    ),

    // ------------------------------------------------------------------ 3
    AwarenessTopic(
      id: 'prevention',
      step: 3,
      title: 'Prevention',
      summary: 'What actually works, including medicine that prevents HIV.',
      icon: Icons.shield_rounded,
      isSensitive: true,
      action: 'Find counselling near me',
      linkedCategory: ServiceCategory.counselling,
      sections: [
        AwarenessSection(
          heading: 'Safe practices',
          points: [
            'Use a condom correctly, every time. They are free at health centres.',
            'Never share needles, syringes, razors or blades.',
            'Insist on sterile, single-use needles for injections and tattoos.',
            'If you are pregnant, get tested. Treatment protects the baby.',
          ],
        ),
        AwarenessSection(
          heading: 'Medicine that prevents HIV',
          points: [
            'PrEP is a daily tablet taken before exposure by people at higher '
                'risk. Taken properly it is highly effective.',
            'PEP is an emergency course started within 72 hours of a possible '
                'exposure. The sooner the better.',
            'Both are prescribed after a test and a conversation with a '
                'clinician. Counsellors on the vans can explain and refer you.',
          ],
          note:
              'PrEP and PEP prevent HIV. They do not prevent other sexually '
              'transmitted infections or pregnancy. Condoms still matter.',
        ),
        AwarenessSection(
          heading: 'Treatment is prevention',
          points: [
            'A person on treatment whose virus is undetectable cannot pass HIV '
                'on through sex.',
            'This is why testing and staying on treatment protect everyone, '
                'not only the person taking the tablets.',
          ],
        ),
        AwarenessSection(
          heading: 'Test regularly',
          points: [
            'Once a year if you are sexually active.',
            'Every three to six months if you have more than one partner or '
                'share injecting equipment.',
            'Before planning a pregnancy, with your partner.',
          ],
        ),
      ],
    ),

    // ------------------------------------------------------------------ 4
    AwarenessTopic(
      id: 'symptoms',
      step: 4,
      title: 'Symptoms & early signs',
      summary: 'Why symptoms are a bad way to know, and testing is a good one.',
      icon: Icons.monitor_heart_rounded,
      isSensitive: true,
      action: 'Find a testing van near me',
      linkedCategory: ServiceCategory.hivTesting,
      sections: [
        AwarenessSection(
          heading: 'Early on (2 to 4 weeks after exposure)',
          points: [
            'Fever, sore throat and tiredness.',
            'A rash that does not itch.',
            'Swollen glands in the neck or armpits.',
            'Body ache, headache, mouth ulcers.',
          ],
          note:
              'This looks exactly like flu, and many people get no symptoms at '
              'all. Symptoms cannot tell you whether you have HIV. Only a test can.',
        ),
        AwarenessSection(
          heading: 'Later, if untreated',
          points: [
            'Losing weight without trying.',
            'Diarrhoea or fever lasting more than a month.',
            'A cough that will not clear, or repeated chest infections.',
            'Infections of the mouth or skin that keep returning.',
          ],
        ),
        AwarenessSection(
          heading: 'Get tested if',
          points: [
            'You had sex without a condom with someone whose status you do not know.',
            'You shared a needle or syringe.',
            'A condom broke or slipped.',
            'You have another sexually transmitted infection.',
            'You are pregnant, or planning to be.',
          ],
        ),
      ],
    ),

    // ------------------------------------------------------------------ 5
    AwarenessTopic(
      id: 'testing',
      step: 5,
      title: 'Testing & diagnosis',
      summary: 'Free, confidential, and finished in about half an hour.',
      icon: Icons.biotech_rounded,
      isSensitive: true,
      action: 'Find the nearest testing van',
      linkedCategory: ServiceCategory.hivTesting,
      sections: [
        AwarenessSection(
          heading: 'What happens',
          points: [
            'A counsellor talks with you privately first.',
            'A finger-prick blood sample is taken.',
            'A rapid test result comes back in about 20 to 30 minutes.',
            'A reactive result is always confirmed with further testing before '
                'anything is concluded.',
          ],
        ),
        AwarenessSection(
          heading: 'Your privacy',
          points: [
            'Testing is free at government centres and on mobile healthcare vans.',
            'You do not have to give ID for a test on a van.',
            'Results are confidential and are not shared with family or employers.',
            'You can bring someone with you, or come alone.',
          ],
        ),
        AwarenessSection(
          heading: 'About timing',
          points: [
            'There is a window after exposure when a test may not detect HIV yet.',
            'A test at three months after the last risk is considered conclusive.',
            'If your exposure was very recent, the counsellor will tell you when '
                'to come back.',
          ],
          note:
              'If a possible exposure was within the last 72 hours, say so '
              'immediately. Emergency preventive treatment may still work.',
        ),
      ],
    ),

    // ------------------------------------------------------------------ 6
    AwarenessTopic(
      id: 'if-positive',
      step: 6,
      title: 'If you test positive',
      summary: 'It is manageable. Here is exactly what to do first.',
      icon: Icons.favorite_rounded,
      isSensitive: true,
      action: 'Talk to a counsellor',
      linkedCategory: ServiceCategory.counselling,
      sections: [
        AwarenessSection(
          heading: 'First, the important part',
          points: [
            'HIV is a long-term condition that is treated, not a death sentence.',
            'Treatment is free in India at government ART centres.',
            'People who start treatment early and stay on it live a normal life.',
          ],
        ),
        AwarenessSection(
          heading: 'Do this in the first week',
          points: [
            'Get the confirmatory test done. The counsellor will arrange it.',
            'Register at your nearest ART centre and start treatment.',
            'Tell your sexual partner or partners so they can be tested. '
                'A counsellor can help you do this.',
            'If you are pregnant, say so straight away. Treatment protects the baby.',
          ],
        ),
        AwarenessSection(
          heading: 'Do not',
          points: [
            'Do not stop eating or working. You do not need to change your life.',
            'Do not take unproven remedies instead of ART.',
            'Do not hide it from your doctor when being treated for anything else.',
            'Do not go through it alone. Counsellors and support groups exist '
                'for exactly this.',
          ],
          note:
              'It is normal to feel frightened or angry. That feeling passes, '
              'and talking to a counsellor makes it pass sooner.',
        ),
      ],
    ),

    // ------------------------------------------------------------------ 7
    AwarenessTopic(
      id: 'treatment',
      step: 7,
      title: 'Treatment & support',
      summary: 'ART, why taking it daily matters, and staying well.',
      icon: Icons.medication_rounded,
      isSensitive: true,
      action: 'Find a van with medicines',
      linkedCategory: ServiceCategory.pharmacy,
      sections: [
        AwarenessSection(
          heading: 'What ART is',
          points: [
            'Antiretroviral therapy, usually one tablet a day.',
            'It stops the virus multiplying and lets the immune system recover.',
            'It is provided free at government ART centres across India.',
            'Most people feel well on it, with few or no side effects.',
          ],
        ),
        AwarenessSection(
          heading: 'Why every day matters',
          points: [
            'Taking it at the same time daily keeps the virus suppressed.',
            'Missing doses lets the virus return and can make the medicine stop working.',
            'After some months of steady treatment the virus becomes undetectable.',
            'Undetectable means it cannot be passed on through sex.',
          ],
          note:
              'Set a daily alarm. Collect your refill before you run out, not '
              'after.',
        ),
        AwarenessSection(
          heading: 'Living well',
          points: [
            'Eat regularly: protein, vegetables, fruit and enough water.',
            'Keep up routine vaccinations and get TB screened when advised.',
            'Cut down alcohol and stop smoking if you can.',
            'Keep every follow-up appointment, even when you feel completely fine.',
          ],
        ),
      ],
    ),

    // ------------------------------------------------------------------ 8
    AwarenessTopic(
      id: 'connect-help',
      step: 8,
      title: 'Connect to help',
      summary: 'Real people you can talk to today.',
      icon: Icons.support_agent_rounded,
      isSensitive: true,
      action: 'Find a counsellor near me',
      linkedCategory: ServiceCategory.counselling,
      sections: [
        AwarenessSection(
          heading: 'Talk to someone now',
          points: [
            'National AIDS helpline 1097. Free, confidential, all hours.',
            'Tele-MANAS 14416 for mental health support.',
            'Counsellors on ArogyaPath vans, in person and without an appointment.',
          ],
        ),
        AwarenessSection(
          heading: 'What a counsellor can do',
          points: [
            'Explain your result and what happens next.',
            'Help you tell a partner or family member.',
            'Register you at an ART centre and follow up.',
            'Connect you to a support group of people in the same position.',
          ],
        ),
        AwarenessSection(
          heading: 'Bring someone with you',
          points: [
            'You are allowed to bring a friend or family member to any visit.',
            'Health workers and NGO staff are bound by confidentiality.',
            'Nothing is recorded against your name on a mobile van unless you '
                'choose to register.',
          ],
        ),
      ],
    ),
  ];
}
