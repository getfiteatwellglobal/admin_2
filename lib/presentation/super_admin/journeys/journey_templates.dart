import 'package:gitfit_admin/model/journey_model.dart';

/// Hardcoded quick-add templates.
/// Each template pre-fills a full Journey (learn cards, quiz, action).
/// Admin can tweak before publishing.

const List<String> kJourneyTags = [
  'Diabetes',
  'Culinary Hacks',
  'Fitness Hacks',
  'Meal Prep',
  'Stress Relief',
  'Weight Loss',
  'Muscle Gain',
  'Sports Performance',
  'Mindfulness',
  'Eye Health',
  'Research Studies',
];

JourneyModel buildTemplate(String tag) {
  switch (tag) {
    case 'Diabetes':
      return JourneyModel(
        title: 'Understanding Diabetes',
        description:
            'Learn how blood sugar works, identify low GI foods, and log your first healthy meal.',
        tag: 'Diabetes',
        xpReward: 40,
        ipReward: 15,
        steps: [
          JourneyStep(
            type: JourneyStepType.learn,
            learnCards: [
              LearnCard(
                title: 'What Is Blood Sugar?',
                body:
                    'Blood glucose is your body\'s main energy source. When it stays too high for too long, it damages blood vessels and nerves. Managing it through diet and movement is the first line of defense.',
              ),
              LearnCard(
                title: 'Glycemic Index Explained',
                body:
                    'The Glycemic Index (GI) ranks foods by how quickly they raise blood sugar. Low GI foods (under 55) like oats, lentils, and most vegetables release glucose slowly, keeping you fuller and more stable.',
              ),
              LearnCard(
                title: 'Key Research Findings',
                body:
                    'Studies show that a diet rich in fiber, healthy fats, and low-GI carbohydrates can reduce HbA1c levels by up to 1–2%, comparable to some medications.',
              ),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.quiz,
            quizQuestion: 'Which food has the LOWEST glycemic index?',
            quizOptions: [
              QuizOption(text: 'White bread', isCorrect: false),
              QuizOption(text: 'Brown rice', isCorrect: false),
              QuizOption(text: 'Lentils', isCorrect: true),
              QuizOption(text: 'Corn flakes', isCorrect: false),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.action,
            actionInstruction: 'Take a photo of your next meal',
            actionTip:
                'Aim for at least 2 colors of vegetables on your plate. Small wins add up!',
            actionType: 'photo',
          ),
        ],
      );

    case 'Culinary Hacks':
      return JourneyModel(
        title: 'Culinary Hacks for Busy People',
        description:
            'Master knife skills, batch cooking, and flavor building in under 5 minutes a day.',
        tag: 'Culinary Hacks',
        xpReward: 35,
        ipReward: 10,
        steps: [
          JourneyStep(
            type: JourneyStepType.learn,
            learnCards: [
              LearnCard(
                title: 'The Power of Batch Cooking',
                body:
                    'Spending 1–2 hours on Sunday prepping proteins and grains can save you 30+ minutes every weekday and reduce the temptation to order takeout.',
              ),
              LearnCard(
                title: 'Building Flavor Without Fat',
                body:
                    'Acids like lemon juice and vinegar, fresh herbs, toasted spices, and garlic can transform a bland dish into something restaurant-quality — without adding empty calories.',
              ),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.quiz,
            quizQuestion:
                'What technique makes cheap cuts of meat tender and flavorful?',
            quizOptions: [
              QuizOption(text: 'Deep frying', isCorrect: false),
              QuizOption(text: 'Slow braising', isCorrect: true),
              QuizOption(text: 'Microwaving', isCorrect: false),
              QuizOption(text: 'Blanching', isCorrect: false),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.action,
            actionInstruction:
                'Take a photo of your batch-prepped ingredients or a dish you cooked today.',
            actionTip:
                'Even prepping just one ingredient counts — chopped onions, cooked grains, washed greens.',
            actionType: 'photo',
          ),
        ],
      );

    case 'Fitness Hacks':
      return JourneyModel(
        title: 'Smarter Fitness Habits',
        description:
            'Science-backed warmup, recovery, and progressive overload techniques.',
        tag: 'Fitness Hacks',
        xpReward: 35,
        ipReward: 10,
        steps: [
          JourneyStep(
            type: JourneyStepType.learn,
            learnCards: [
              LearnCard(
                title: 'Why Warmup Matters',
                body:
                    'A proper 5–10 minute warmup increases blood flow to muscles, improves range of motion, and reduces injury risk by up to 50%. Dynamic stretches beat static ones before a workout.',
              ),
              LearnCard(
                title: 'Progressive Overload',
                body:
                    'Your muscles grow when you challenge them beyond what they are used to. Add 5% more weight, 1 more rep, or reduce rest by 10 seconds each week.',
              ),
              LearnCard(
                title: 'Recovery Is Where Growth Happens',
                body:
                    'Muscles don\'t grow during the workout — they grow during rest. Aim for 7–9 hours of sleep and 48 hours between training the same muscle group.',
              ),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.quiz,
            quizQuestion:
                'Which is the BEST type of stretching to do BEFORE a workout?',
            quizOptions: [
              QuizOption(text: 'Static stretching', isCorrect: false),
              QuizOption(text: 'Dynamic stretching', isCorrect: true),
              QuizOption(text: 'PNF stretching', isCorrect: false),
              QuizOption(text: 'No stretching needed', isCorrect: false),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.action,
            actionInstruction:
                'Log today\'s workout or take a photo after your session.',
            actionTip:
                'Even a 10-minute walk counts. Consistency beats intensity in the long run.',
            actionType: 'photo',
          ),
        ],
      );

    case 'Meal Prep':
      return JourneyModel(
        title: 'Meal Prep Mastery',
        description:
            'Learn portioning, macro basics, and food storage to eat healthy all week.',
        tag: 'Meal Prep',
        xpReward: 35,
        ipReward: 10,
        steps: [
          JourneyStep(
            type: JourneyStepType.learn,
            learnCards: [
              LearnCard(
                title: 'The Macro Framework',
                body:
                    'Every meal should have protein (chicken, fish, legumes), complex carbs (oats, sweet potato, brown rice), and healthy fats (avocado, olive oil, nuts). This combination keeps you full and fueled.',
              ),
              LearnCard(
                title: 'Smart Food Storage',
                body:
                    'Cooked proteins last 4 days in the fridge. Grains and roasted veggies last 5 days. Freeze anything beyond that. Label containers with the date so nothing gets wasted.',
              ),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.quiz,
            quizQuestion:
                'How many days can safely store cooked chicken in the refrigerator?',
            quizOptions: [
              QuizOption(text: '1–2 days', isCorrect: false),
              QuizOption(text: '3–4 days', isCorrect: true),
              QuizOption(text: '7 days', isCorrect: false),
              QuizOption(text: '10 days', isCorrect: false),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.action,
            actionInstruction:
                'Take a photo of your prepped meal containers for the week.',
            actionTip:
                'Start small — prep just proteins and grains. Add veggies next week.',
            actionType: 'photo',
          ),
        ],
      );

    case 'Stress Relief':
      return JourneyModel(
        title: 'Stress Relief Toolkit',
        description:
            'Understand cortisol, breathing techniques, and how cooking can lower stress.',
        tag: 'Stress Relief',
        xpReward: 35,
        ipReward: 10,
        steps: [
          JourneyStep(
            type: JourneyStepType.learn,
            learnCards: [
              LearnCard(
                title: 'Why Cooking Lowers Stress',
                body:
                    'Cooking shifts your focus to the present moment and helps lower cortisol (the stress hormone). It also gives you a sense of control and accomplishment.',
              ),
              LearnCard(
                title: 'The Science of Cortisol',
                body:
                    'Cortisol spikes during stress and suppresses digestion, immunity, and sleep. Chronic high cortisol leads to weight gain, brain fog, and burnout. Movement, sleep, and deep breathing are proven reducers.',
              ),
              LearnCard(
                title: '4-7-8 Breathing',
                body:
                    'Inhale for 4 counts, hold for 7, exhale for 8. Repeat 4 times. This activates your parasympathetic nervous system and reduces acute stress within minutes.',
              ),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.quiz,
            quizQuestion:
                'Which nutrient helps regulate the stress hormone cortisol?',
            quizOptions: [
              QuizOption(text: 'Sugar', isCorrect: false),
              QuizOption(text: 'Vitamin C', isCorrect: false),
              QuizOption(text: 'Omega-3', isCorrect: true),
              QuizOption(text: 'Trans Fat', isCorrect: false),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.action,
            actionInstruction:
                'Complete one 4-7-8 breathing cycle (4 rounds) right now, then take a photo of your calm space.',
            actionTip: 'A tidy space helps calm your mind.',
            actionType: 'photo',
          ),
        ],
      );

    case 'Weight Loss':
      return JourneyModel(
        title: 'Sustainable Weight Loss',
        description:
            'Caloric deficit, satiety-boosting foods, and metabolism basics.',
        tag: 'Weight Loss',
        xpReward: 40,
        ipReward: 15,
        steps: [
          JourneyStep(
            type: JourneyStepType.learn,
            learnCards: [
              LearnCard(
                title: 'Caloric Deficit Basics',
                body:
                    'A deficit of 500 calories/day leads to roughly 0.5 kg of fat loss per week. The key is making that deficit sustainable — not starving yourself, but choosing foods that fill you up on fewer calories.',
              ),
              LearnCard(
                title: 'High-Volume, Low-Calorie Foods',
                body:
                    'Vegetables, broth-based soups, fruits, and lean proteins are high in volume and nutrients but low in calories. They stretch your stomach and send satiety signals to your brain.',
              ),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.quiz,
            quizQuestion:
                'Which macronutrient is most effective at keeping you full longer?',
            quizOptions: [
              QuizOption(text: 'Simple carbohydrates', isCorrect: false),
              QuizOption(text: 'Protein', isCorrect: true),
              QuizOption(text: 'Saturated fat', isCorrect: false),
              QuizOption(text: 'Sugar', isCorrect: false),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.action,
            actionInstruction:
                'Log your meals today using the app or take a photo of every meal.',
            actionTip:
                'Research shows people who track their food lose 2x more weight. Start today.',
            actionType: 'photo',
          ),
        ],
      );

    case 'Muscle Gain':
      return JourneyModel(
        title: 'Build Muscle the Right Way',
        description:
            'Protein timing, progressive overload, and recovery for optimal muscle growth.',
        tag: 'Muscle Gain',
        xpReward: 40,
        ipReward: 15,
        steps: [
          JourneyStep(
            type: JourneyStepType.learn,
            learnCards: [
              LearnCard(
                title: 'How Muscles Grow',
                body:
                    'When you lift weights, you create micro-tears in muscle fibers. During rest, your body repairs them larger and stronger. This process is called muscle protein synthesis.',
              ),
              LearnCard(
                title: 'Protein Timing',
                body:
                    'Aim for 1.6–2.2g of protein per kg of body weight daily. Spread it across 3–5 meals. A post-workout meal with 20–40g of protein within 2 hours maximizes synthesis.',
              ),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.quiz,
            quizQuestion:
                'How much protein per kg of body weight is recommended for muscle gain?',
            quizOptions: [
              QuizOption(text: '0.5g/kg', isCorrect: false),
              QuizOption(text: '1.0g/kg', isCorrect: false),
              QuizOption(text: '1.6–2.2g/kg', isCorrect: true),
              QuizOption(text: '5g/kg', isCorrect: false),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.action,
            actionInstruction:
                'Log a lift you did today or take a photo of your post-workout meal.',
            actionTip:
                'Include your protein source in the photo — chicken, fish, eggs, or legumes.',
            actionType: 'photo',
          ),
        ],
      );

    case 'Sports Performance':
      return JourneyModel(
        title: 'Optimize Your Sports Performance',
        description:
            'Sport-specific conditioning, nutrition timing, and hydration strategies.',
        tag: 'Sports Performance',
        xpReward: 40,
        ipReward: 15,
        steps: [
          JourneyStep(
            type: JourneyStepType.learn,
            learnCards: [
              LearnCard(
                title: 'Carb Loading for Events',
                body:
                    'For endurance events over 90 minutes, increasing carbohydrate intake 2–3 days before significantly improves performance. Prioritize complex carbs like oats, pasta, and rice.',
              ),
              LearnCard(
                title: 'Hydration Is a Skill',
                body:
                    'Even 2% dehydration reduces strength and endurance by up to 10%. Drink 500ml 2 hours before exercise, and sip 150–250ml every 15 minutes during activity.',
              ),
              LearnCard(
                title: 'Sport-Specific Conditioning',
                body:
                    'Cross-training with agility drills, plyometrics, and mobility work reduces injury risk and improves sport-specific movement patterns regardless of your sport.',
              ),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.quiz,
            quizQuestion:
                'How much does 2% dehydration reduce athletic performance?',
            quizOptions: [
              QuizOption(text: 'No effect', isCorrect: false),
              QuizOption(text: '2–5%', isCorrect: false),
              QuizOption(text: 'Up to 10%', isCorrect: true),
              QuizOption(text: 'Over 50%', isCorrect: false),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.action,
            actionInstruction:
                'Take a photo of your training session or post-sport meal today.',
            actionTip:
                'Track how much water you drank today. Start by noting your first bottle.',
            actionType: 'photo',
          ),
        ],
      );

    case 'Mindfulness':
      return JourneyModel(
        title: 'Introduction to Mindfulness',
        description:
            'Body scan, breath awareness, and daily mindfulness practices.',
        tag: 'Mindfulness',
        xpReward: 35,
        ipReward: 10,
        steps: [
          JourneyStep(
            type: JourneyStepType.learn,
            learnCards: [
              LearnCard(
                title: 'What Is Mindfulness?',
                body:
                    'Mindfulness is paying attention to the present moment, on purpose, without judgment. Research shows regular practice reduces anxiety, improves focus, and lowers blood pressure.',
              ),
              LearnCard(
                title: 'The Body Scan',
                body:
                    'Lie down, close your eyes. Slowly move your attention from your feet to your head, noticing sensations without trying to change them. This activates the rest-and-digest response.',
              ),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.quiz,
            quizQuestion: 'What does mindfulness primarily focus on?',
            quizOptions: [
              QuizOption(text: 'Thinking about the future', isCorrect: false),
              QuizOption(text: 'Reliving positive memories', isCorrect: false),
              QuizOption(text: 'Present-moment awareness', isCorrect: true),
              QuizOption(text: 'Eliminating all thoughts', isCorrect: false),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.action,
            actionInstruction:
                'Complete a 2-minute breath-focus exercise: breathe in for 4 counts, out for 4. Then take a photo of your space.',
            actionTip:
                'Find a quiet spot. Even 2 minutes daily changes your brain over time.',
            actionType: 'photo',
          ),
        ],
      );

    case 'Eye Health':
      return JourneyModel(
        title: 'Protect Your Eye Health',
        description:
            'Screen fatigue relief, vision-supporting nutrients, and the 20-20-20 rule.',
        tag: 'Eye Health',
        xpReward: 30,
        ipReward: 10,
        steps: [
          JourneyStep(
            type: JourneyStepType.learn,
            learnCards: [
              LearnCard(
                title: 'Digital Eye Strain',
                body:
                    'Staring at screens reduces your blink rate from 15–20 blinks/min to 5–7, causing dryness, blur, and headaches. The 20-20-20 rule: every 20 minutes, look at something 20 feet away for 20 seconds.',
              ),
              LearnCard(
                title: 'Nutrients for Vision',
                body:
                    'Lutein and zeaxanthin (found in leafy greens and eggs) protect the macula. Omega-3 fatty acids reduce dry eye. Vitamin A (from carrots and sweet potato) supports night vision.',
              ),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.quiz,
            quizQuestion: 'What is the 20-20-20 rule for eye health?',
            quizOptions: [
              QuizOption(
                  text: 'Every 20 min, look 20 feet away for 20 seconds',
                  isCorrect: true),
              QuizOption(
                  text: 'Blink 20 times every 20 minutes', isCorrect: false),
              QuizOption(text: 'Sleep 20 min every 20 hours', isCorrect: false),
              QuizOption(
                  text: 'Eat 20 carrots every 20 days', isCorrect: false),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.action,
            actionInstruction:
                'Do the 20-20-20 exercise right now, then take a photo of something 20 feet away.',
            actionTip:
                'Set a timer on your phone to remind you every 20 minutes while working.',
            actionType: 'photo',
          ),
        ],
      );

    case 'Research Studies':
    default:
      return JourneyModel(
        title: 'Research Studies Digest',
        description:
            'Stay informed on the latest health research with easy-to-understand summaries.',
        tag: 'Research Studies',
        xpReward: 35,
        ipReward: 10,
        steps: [
          JourneyStep(
            type: JourneyStepType.learn,
            learnCards: [
              LearnCard(
                title: 'This Week\'s Study',
                body:
                    '[Admin: Replace this with the study title and a 2–3 sentence summary of its key finding and why it matters to your users.]',
              ),
              LearnCard(
                title: 'What This Means for You',
                body:
                    '[Admin: Explain the practical takeaway — what should the user do differently based on this research?]',
              ),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.quiz,
            quizQuestion:
                '[Admin: Write a comprehension question about the study above.]',
            quizOptions: [
              QuizOption(text: 'Option A', isCorrect: false),
              QuizOption(text: 'Option B — Correct', isCorrect: true),
              QuizOption(text: 'Option C', isCorrect: false),
              QuizOption(text: 'Option D', isCorrect: false),
            ],
          ),
          JourneyStep(
            type: JourneyStepType.action,
            actionInstruction:
                'Write a 1–2 sentence reflection: what\'s one thing you\'ll do differently based on this study?',
            actionTip:
                'There is no right or wrong answer. Honesty with yourself is what counts.',
            actionType: 'text',
          ),
        ],
      );
  }
}
