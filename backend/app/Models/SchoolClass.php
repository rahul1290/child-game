<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class SchoolClass extends Model
{
    protected $table = 'classes';

    protected $fillable = [
        'grade_number',
        'code',
        'name_en',
        'name_hi',
        'description_en',
        'description_hi',
        'sort_order',
        'is_active',
    ];

    protected $casts = [
        'grade_number' => 'integer',
        'sort_order' => 'integer',
        'is_active' => 'boolean',
    ];

    public function topics()
    {
        return $this->hasMany(Topic::class, 'class_id');
    }

    public function questions()
    {
        return $this->hasMany(Question::class, 'class_id');
    }

    public function studentProfiles()
    {
        return $this->hasMany(StudentProfile::class, 'class_id');
    }
}
