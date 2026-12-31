<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Subject extends Model
{
    protected $fillable = [
        'code',
        'name_en',
        'name_hi',
        'description_en',
        'description_hi',
        'icon_key',
        'color_hex',
        'sort_order',
        'is_active',
    ];

    protected $casts = [
        'sort_order' => 'integer',
        'is_active' => 'boolean',
    ];

    public function topics()
    {
        return $this->hasMany(Topic::class, 'subject_id');
    }

    public function questions()
    {
        return $this->hasMany(Question::class, 'subject_id');
    }
}
