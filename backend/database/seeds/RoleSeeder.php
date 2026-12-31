<?php

use App\Models\Role;
use Illuminate\Database\Seeder;

class RoleSeeder extends Seeder
{
    public function run()
    {
        $roles = [
            ['slug' => 'admin', 'name' => 'Administrator', 'description' => 'Full platform administration, approval, and publishing'],
            ['slug' => 'teacher', 'name' => 'Teacher', 'description' => 'Create and submit bilingual and interactive questions'],
            ['slug' => 'parent', 'name' => 'Parent', 'description' => 'Manage child learning profiles and consent'],
            ['slug' => 'student', 'name' => 'Student', 'description' => 'Play games, earn stars, and learn offline/online'],
        ];

        foreach ($roles as $role) {
            Role::updateOrCreate(['slug' => $role['slug']], $role);
        }
    }
}
