<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class LearningWorld extends Model
{
    protected $fillable = [
        'slug',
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

    public function activities()
    {
        return $this->hasMany(Activity::class, 'learning_world_id');
    }
}
