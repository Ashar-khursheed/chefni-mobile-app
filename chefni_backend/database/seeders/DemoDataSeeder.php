<?php

namespace Database\Seeders;

use App\Models\ShoppingListItem;
use App\Models\StaffMember;
use App\Models\Store;
use App\Models\Subscription;
use App\Models\User;
use Illuminate\Database\Seeder;

/**
 * Fills out everything that only looks real once there is more than the
 * three accounts UserSeeder creates: admin dashboard numbers, a populated
 * Restaurant Pro account for the staff/white-label screens, and a starter
 * shopping list so the demo creator account isn't staring at an empty state.
 */
class DemoDataSeeder extends Seeder
{
    public function run(): void
    {
        $this->seedDashboardUsers();
        $this->seedRestaurantProAccount();
        $this->seedShoppingList();
    }

    /** Spreads signups across the last week so the admin trend chart has a shape. */
    private function seedDashboardUsers(): void
    {
        $people = [
            ['Ayesha Raza', 'ayesha.raza', 'free', 'PK', false],
            ['Bilal Ahmed', 'bilal.ahmed', 'creator', 'PK', false],
            ['Sana Tariq', 'sana.tariq', 'creator_trial', 'PK', true],
            ['Hamza Sheikh', 'hamza.sheikh', 'free', 'PK', false],
            ['Fatima Noor', 'fatima.noor', 'creator', 'AE', false],
            ['Omar Siddiqui', 'omar.siddiqui', 'free', 'AE', false],
            ['Layla Hassan', 'layla.hassan', 'creator_trial', 'AE', true],
            ['Yusuf Malik', 'yusuf.malik', 'restaurant_pro', 'PK', false],
            ['Maria Khan', 'maria.khan', 'free', 'US', false],
            ['Daniyal Iqbal', 'daniyal.iqbal', 'creator', 'US', false],
            ['Noor Fatima', 'noor.fatima', 'free', 'PK', false],
            ['Saad Qureshi', 'saad.qureshi', 'creator_trial', 'PK', true],
            ['Hira Baig', 'hira.baig', 'free', 'AE', false],
            ['Usman Ghani', 'usman.ghani', 'creator', 'PK', false],
            ['Zoya Farooq', 'zoya.farooq', 'free', 'US', false],
        ];

        $gateways = ['card', 'jazzcash', 'easypaisa', 'bank'];
        $daysAgoCycle = [6, 6, 5, 5, 4, 3, 3, 2, 2, 1, 1, 0, 0, 0, 0];

        foreach ($people as $i => [$name, $handle, $tier, $country, $onTrial]) {
            $createdAt = now()->subDays($daysAgoCycle[$i] ?? 0)->subHours($i);

            $user = User::updateOrCreate(
                ['email' => "{$handle}@chefni.app"],
                [
                    'name' => $name,
                    'password' => 'password123',
                    'role' => 'user',
                    'subscription_tier' => $tier,
                    'trial_active' => $onTrial,
                    'trial_ends_at' => $onTrial ? now()->addDays(14) : null,
                    'country_code' => $country,
                    'created_at' => $createdAt,
                ]
            );
            // updateOrCreate touches updated_at but leaves a matched row's
            // created_at alone, so a forced backdate needs its own save.
            $user->created_at = $createdAt;
            $user->saveQuietly();

            if ($tier === 'free') {
                continue;
            }

            Subscription::updateOrCreate(
                ['user_id' => $user->id],
                [
                    'tier' => $tier === 'creator_trial' ? 'creator' : $tier,
                    'billing_cycle' => $i % 3 === 0 ? 'yearly' : 'monthly',
                    'payment_method' => $gateways[$i % count($gateways)],
                    'status' => $onTrial ? 'trialing' : 'active',
                    'price_label' => $tier === 'restaurant_pro' ? 'Rs. 7,999/mo' : 'Rs. 1,499/mo',
                    'country_code' => $country,
                    'trial_ends_at' => $onTrial ? now()->addDays(14) : null,
                    'current_period_ends_at' => now()->addDays(30 - ($daysAgoCycle[$i] ?? 0)),
                ]
            );
        }
    }

    /** A fully populated Restaurant Pro account for the staff/white-label screens. */
    private function seedRestaurantProAccount(): void
    {
        $owner = User::updateOrCreate(
            ['email' => 'restaurant@chefni.app'],
            [
                'name' => 'Bella Italia Kitchen',
                'password' => 'password123',
                'role' => 'user',
                'subscription_tier' => 'restaurant_pro',
                'trial_active' => false,
                'country_code' => 'PK',
                'brand_name' => 'Bella Italia',
                'brand_logo_url' => null,
                'white_label_enabled' => true,
            ]
        );

        Subscription::updateOrCreate(
            ['user_id' => $owner->id],
            [
                'tier' => 'restaurant_pro',
                'billing_cycle' => 'yearly',
                'payment_method' => 'card',
                'status' => 'active',
                'price_label' => 'Rs. 79,999/yr',
                'country_code' => 'PK',
                'current_period_ends_at' => now()->addMonths(10),
            ]
        );

        $store = Store::updateOrCreate(
            ['user_id' => $owner->id, 'name' => 'Bella Italia — Gulberg'],
            ['address' => 'MM Alam Road, Gulberg III, Lahore', 'is_default' => true]
        );

        $staff = [
            ['Chef Imran Latif', 'manager', '0300-1234567'],
            ['Chef Ayesha Malik', 'chef', '0301-2345678'],
            ['Ali Hassan', 'staff', '0302-3456789'],
            ['Bushra Kareem', 'staff', '0303-4567890'],
        ];

        foreach ($staff as [$name, $role, $phone]) {
            StaffMember::updateOrCreate(
                ['user_id' => $owner->id, 'name' => $name],
                [
                    'store_id' => $store->id,
                    'role' => $role,
                    'phone' => $phone,
                    'is_active' => true,
                ]
            );
        }
    }

    /** So the demo creator account's shopping list isn't an empty state by default. */
    private function seedShoppingList(): void
    {
        $user = User::where('email', 'creator@chefni.app')->first();
        if (! $user) {
            return;
        }

        $items = [
            ['1kg beef shank', 'Karachi Beef Nihari', false],
            ['Nihari masala', 'Karachi Beef Nihari', false],
            ['300g fettuccine', 'Creamy Garlic Butter Pasta', true],
            ['Heavy cream', 'Creamy Garlic Butter Pasta', false],
            ['Green curry paste', 'Thai Green Curry', false],
            ['Dark chocolate', 'Chocolate Lava Cake', true],
            ['Lemons', 'Added manually', false],
        ];

        foreach ($items as [$name, $category, $checked]) {
            ShoppingListItem::updateOrCreate(
                ['user_id' => $user->id, 'name' => $name],
                ['category' => $category, 'is_checked' => $checked]
            );
        }
    }
}
