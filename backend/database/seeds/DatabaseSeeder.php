<?php

use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     *
     * @return void
     */
    public function run()
    {
        $this->call([
            RoleSeeder::class,
            AcademicSeeder::class,
            UserSeeder::class,
            InteractionTypeSeeder::class,
            CharacterSeeder::class,
            GameSeeder::class,
            SampleQuestionSeeder::class,
            InitialReleaseSeeder::class,
            ToddlerQuestionSeeder::class,
            ToddlerEditionSeeder::class,
        ]);
    }
}
