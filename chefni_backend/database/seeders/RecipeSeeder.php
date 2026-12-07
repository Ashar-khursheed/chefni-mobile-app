<?php

namespace Database\Seeders;

use App\Models\Ingredient;
use App\Models\Recipe;
use App\Models\RecipeStep;
use App\Models\Reel;
use App\Models\User;
use Illuminate\Database\Seeder;

class RecipeSeeder extends Seeder
{
    public function run(): void
    {
        $chef = User::where('email', 'rabia@chefni.app')->firstOrFail();

        foreach ($this->recipes() as $data) {
            $recipe = Recipe::updateOrCreate(
                ['slug' => $data['slug']],
                [
                    'user_id' => $chef->id,
                    'title' => $data['title'],
                    'cuisine' => $data['cuisine'],
                    'difficulty' => $data['difficulty'],
                    'calories' => $data['calories'],
                    'hero_image_url' => $data['hero_image_url'],
                    'tags' => $data['tags'],
                    'likes_count' => $data['likes_count'],
                    'comments_count' => $data['comments_count'],
                    'prep_time_mins' => $data['prep'],
                    'cook_time_mins' => $data['cook'],
                    'servings_base' => $data['servings'],
                    'is_official' => true,
                    'is_published' => true,
                ]
            );

            $recipe->ingredients()->delete();
            foreach ($data['ingredients'] as $i => $line) {
                Ingredient::create([
                    'recipe_id' => $recipe->id,
                    'raw_line' => $line,
                    'position' => $i,
                    'name' => $line,
                    'quantity' => 1,
                    'unit' => '',
                    'category' => 'General',
                ]);
            }

            $recipe->steps()->delete();
            foreach ($data['steps'] as $i => $instruction) {
                RecipeStep::create([
                    'recipe_id' => $recipe->id,
                    'position' => $i + 1,
                    'instruction' => $instruction,
                ]);
            }

            Reel::updateOrCreate(
                ['recipe_id' => $recipe->id],
                [
                    'user_id' => $chef->id,
                    'title' => $data['title'],
                    'video_url' => $data['video_url'],
                    'duration_sec' => $data['reel_seconds'],
                    'watermark_applied' => true,
                    'is_official' => true,
                    'likes_count' => $data['likes_count'],
                    'views_count' => $data['likes_count'] * 12,
                ]
            );
        }
    }

    private function recipes(): array
    {
        // Google's old public sample bucket now returns AccessDenied, and
        // samplelib.com serves these through a redirect at 2.8-21.6MB per
        // clip on a slow, uncached host - the actual cause of "reels load
        // slow" with placeholder data. Flutter's own asset CDN (GitHub raw,
        // fast + no redirect) serves the same two CC0 clips at 1.3-2.4MB.
        $sample = 'https://raw.githubusercontent.com/flutter/assets-for-api-docs/main/assets/videos/';

        return [
            [
                'slug' => 'nihari',
                'title' => 'Karachi Beef Nihari',
                'cuisine' => 'Pakistani',
                'difficulty' => 'Medium',
                'prep' => 20, 'cook' => 180, 'servings' => 6, 'calories' => 420,
                'likes_count' => 1243, 'comments_count' => 86, 'reel_seconds' => 45,
                'video_url' => $sample.'bee.mp4',
                'hero_image_url' => 'https://images.unsplash.com/photo-1544025162-d76694265947?w=800&q=80',
                'tags' => ['Pakistani', 'Comfort Food', 'Spicy'],
                'ingredients' => [
                    '1kg beef shank, bone-in',
                    '1/2 cup Nihari masala',
                    '4 tbsp ghee',
                    '2 onions, sliced',
                    '1/4 cup flour, for gravy',
                    'Ginger, chili, lime to garnish',
                ],
                'steps' => [
                    'Sear beef shank in ghee until browned on all sides.',
                    'Add sliced onions and Nihari masala, cook until fragrant.',
                    'Add water, bring to a boil, then simmer covered for 3 hours until tender.',
                    'Whisk flour with water and stir into the gravy to thicken.',
                    'Garnish with ginger, green chili and lime before serving.',
                ],
            ],
            [
                'slug' => 'pasta',
                'title' => 'Creamy Garlic Butter Pasta',
                'cuisine' => 'Italian',
                'difficulty' => 'Easy',
                'prep' => 10, 'cook' => 15, 'servings' => 4, 'calories' => 560,
                'likes_count' => 892, 'comments_count' => 41, 'reel_seconds' => 38,
                'video_url' => $sample.'butterfly.mp4',
                'hero_image_url' => 'https://images.unsplash.com/photo-1551183053-bf91a1d81141?w=800&q=80',
                'tags' => ['Italian', 'Quick', 'Vegetarian'],
                'ingredients' => [
                    '300g fettuccine',
                    '4 tbsp butter',
                    '6 cloves garlic, minced',
                    '1 cup heavy cream',
                    '1/2 cup parmesan, grated',
                    'Salt, pepper, parsley',
                ],
                'steps' => [
                    'Boil pasta in salted water until al dente; reserve 1 cup pasta water.',
                    'Melt butter, sauté garlic until golden and fragrant.',
                    'Pour in cream, simmer gently for 3 minutes.',
                    'Toss in pasta and parmesan, loosen with pasta water as needed.',
                    'Finish with parsley, season, and serve immediately.',
                ],
            ],
            [
                'slug' => 'curry',
                'title' => 'Thai Green Curry',
                'cuisine' => 'Thai',
                'difficulty' => 'Medium',
                'prep' => 15, 'cook' => 25, 'servings' => 4, 'calories' => 480,
                'likes_count' => 734, 'comments_count' => 29, 'reel_seconds' => 52,
                'video_url' => $sample.'bee.mp4',
                'hero_image_url' => 'https://images.unsplash.com/photo-1455619452474-d2be8b1e70cd?w=800&q=80',
                'tags' => ['Thai', 'Spicy', 'Dairy-free'],
                'ingredients' => [
                    '3 tbsp green curry paste',
                    '400ml coconut milk',
                    '300g chicken thigh, sliced',
                    '1 eggplant, cubed',
                    'Thai basil leaves',
                    'Fish sauce, palm sugar',
                ],
                'steps' => [
                    'Fry curry paste in a splash of coconut milk until fragrant.',
                    'Add chicken, cook until sealed.',
                    'Pour in remaining coconut milk, add eggplant, simmer 15 minutes.',
                    'Season with fish sauce and palm sugar to taste.',
                    'Stir through Thai basil just before serving.',
                ],
            ],
            [
                'slug' => 'lava',
                'title' => 'Chocolate Lava Cake',
                'cuisine' => 'Dessert',
                'difficulty' => 'Easy',
                'prep' => 15, 'cook' => 12, 'servings' => 4, 'calories' => 390,
                'likes_count' => 2104, 'comments_count' => 158, 'reel_seconds' => 41,
                'video_url' => $sample.'butterfly.mp4',
                'hero_image_url' => 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=800&q=80',
                'tags' => ['Dessert', 'Chocolate', '30-min'],
                'ingredients' => [
                    '200g dark chocolate',
                    '200g butter',
                    '4 eggs + 4 yolks',
                    '150g sugar',
                    '80g flour',
                    'Butter and cocoa for ramekins',
                ],
                'steps' => [
                    'Melt chocolate and butter together until smooth.',
                    'Whisk eggs, yolks and sugar until pale and thick.',
                    'Fold chocolate mixture into eggs, then fold in flour.',
                    'Pour into buttered ramekins, chill 15 minutes.',
                    'Bake at 220°C for 12 minutes until edges set, centre stays soft.',
                ],
            ],
            [
                'slug' => 'chicken',
                'title' => 'Grilled Lemon Herb Chicken',
                'cuisine' => 'Healthy',
                'difficulty' => 'Easy',
                'prep' => 15, 'cook' => 20, 'servings' => 4, 'calories' => 340,
                'likes_count' => 611, 'comments_count' => 22, 'reel_seconds' => 35,
                'video_url' => $sample.'bee.mp4',
                'hero_image_url' => 'https://images.unsplash.com/photo-1532550907401-a500c9a57435?w=800&q=80',
                'tags' => ['Healthy', 'High-protein', 'Grilled'],
                'ingredients' => [
                    '4 chicken breasts',
                    '2 lemons, juiced and zested',
                    '3 tbsp olive oil',
                    '2 cloves garlic, minced',
                    'Fresh rosemary and thyme',
                    'Salt and pepper',
                ],
                'steps' => [
                    'Whisk lemon juice, zest, oil, garlic and herbs into a marinade.',
                    'Marinate chicken for at least 30 minutes.',
                    'Grill over medium-high heat, 6-7 minutes per side.',
                    'Rest for 5 minutes before slicing.',
                    'Serve with extra lemon wedges.',
                ],
            ],
            [
                'slug' => 'biryani',
                'title' => 'Chicken Biryani',
                'cuisine' => 'Pakistani',
                'difficulty' => 'Medium',
                'prep' => 25, 'cook' => 50, 'servings' => 6, 'calories' => 510,
                'likes_count' => 1876, 'comments_count' => 134, 'reel_seconds' => 48,
                'video_url' => $sample.'bee.mp4',
                'hero_image_url' => 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=800&q=80',
                'tags' => ['Pakistani', 'Rice', 'Spicy'],
                'ingredients' => [
                    '1kg chicken, bone-in pieces',
                    '750g basmati rice, soaked',
                    '1 cup yogurt',
                    '3 onions, fried crisp',
                    'Biryani masala, whole spices',
                    'Saffron milk, fresh mint, coriander',
                ],
                'steps' => [
                    'Marinate chicken in yogurt and biryani masala for 1 hour.',
                    'Cook marinated chicken until the oil separates from the masala.',
                    'Parboil rice with whole spices until 70% done.',
                    'Layer rice over the chicken, top with fried onions, mint and saffron milk.',
                    'Seal the pot and cook on low "dum" heat for 20 minutes before mixing gently.',
                ],
            ],
            [
                'slug' => 'butter-chicken',
                'title' => 'Butter Chicken',
                'cuisine' => 'Indian',
                'difficulty' => 'Medium',
                'prep' => 20, 'cook' => 30, 'servings' => 4, 'calories' => 460,
                'likes_count' => 1532, 'comments_count' => 97, 'reel_seconds' => 44,
                'video_url' => $sample.'bee.mp4',
                'hero_image_url' => 'https://images.unsplash.com/photo-1588166524941-3bf61a9c41db?w=800&q=80',
                'tags' => ['Indian', 'Creamy', 'Comfort Food'],
                'ingredients' => [
                    '500g chicken thigh, cubed',
                    '2 tbsp butter',
                    '1 cup tomato puree',
                    '1/2 cup cream',
                    '1 tbsp ginger-garlic paste',
                    'Garam masala, kasuri methi',
                ],
                'steps' => [
                    'Marinate and grill or pan-sear the chicken until charred at the edges.',
                    'Sauté ginger-garlic paste in butter until fragrant.',
                    'Add tomato puree and simmer until the oil separates.',
                    'Stir in cream and garam masala, simmer gently.',
                    'Fold in the grilled chicken and finish with kasuri methi.',
                ],
            ],
            [
                'slug' => 'bbq-chicken-pizza',
                'title' => 'BBQ Chicken Pizza',
                'cuisine' => 'Italian',
                'difficulty' => 'Easy',
                'prep' => 20, 'cook' => 15, 'servings' => 4, 'calories' => 540,
                'likes_count' => 980, 'comments_count' => 52, 'reel_seconds' => 36,
                'video_url' => $sample.'butterfly.mp4',
                'hero_image_url' => 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800&q=80',
                'tags' => ['Italian', 'Cheesy', 'Weeknight'],
                'ingredients' => [
                    '1 pizza base',
                    '1/3 cup BBQ sauce',
                    '200g shredded cooked chicken',
                    '1 1/2 cups mozzarella',
                    '1/2 red onion, sliced',
                    'Fresh coriander to finish',
                ],
                'steps' => [
                    'Preheat the oven as hot as it will go with a tray inside.',
                    'Spread BBQ sauce over the pizza base as the sauce layer.',
                    'Top with shredded chicken, mozzarella and sliced red onion.',
                    'Bake until the crust is golden and the cheese is bubbling.',
                    'Scatter fresh coriander over the top before slicing.',
                ],
            ],
            [
                'slug' => 'caesar-salad',
                'title' => 'Classic Caesar Salad',
                'cuisine' => 'Healthy',
                'difficulty' => 'Easy',
                'prep' => 15, 'cook' => 5, 'servings' => 2, 'calories' => 310,
                'likes_count' => 540, 'comments_count' => 18, 'reel_seconds' => 28,
                'video_url' => $sample.'butterfly.mp4',
                'hero_image_url' => 'https://images.unsplash.com/photo-1550304943-4f24f54ddde9?w=800&q=80',
                'tags' => ['Healthy', 'Salad', 'Quick'],
                'ingredients' => [
                    '1 romaine lettuce, chopped',
                    '1/2 cup parmesan, shaved',
                    '1 cup croutons',
                    '1/3 cup Caesar dressing',
                    'Anchovy fillets, optional',
                    'Cracked black pepper',
                ],
                'steps' => [
                    'Wash and dry the romaine thoroughly so the dressing clings.',
                    'Toss the lettuce with Caesar dressing until evenly coated.',
                    'Add croutons and half the parmesan, toss again.',
                    'Plate and top with remaining parmesan and anchovies if using.',
                    'Finish with a generous crack of black pepper.',
                ],
            ],
            [
                'slug' => 'salmon-sushi',
                'title' => 'Salmon Sushi Rolls',
                'cuisine' => 'Japanese',
                'difficulty' => 'Hard',
                'prep' => 40, 'cook' => 20, 'servings' => 4, 'calories' => 380,
                'likes_count' => 1420, 'comments_count' => 76, 'reel_seconds' => 50,
                'video_url' => $sample.'bee.mp4',
                'hero_image_url' => 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=800&q=80',
                'tags' => ['Japanese', 'Seafood', 'Date Night'],
                'ingredients' => [
                    '2 cups sushi rice',
                    '1/4 cup rice vinegar seasoning',
                    '300g sushi-grade salmon',
                    '1 avocado, sliced',
                    'Nori sheets',
                    'Soy sauce, wasabi, pickled ginger',
                ],
                'steps' => [
                    'Cook sushi rice and season with the vinegar mixture while warm.',
                    'Lay nori on a bamboo mat and spread an even layer of rice.',
                    'Arrange salmon and avocado in a line across the rice.',
                    'Roll tightly using the mat, sealing the edge with a little water.',
                    'Slice with a wet, sharp knife and serve with soy, wasabi and ginger.',
                ],
            ],
        ];
    }
}
