<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ReelComment extends Model
{
    use HasFactory;

    protected $fillable = [
        'reel_id',
        'user_id',
        'body',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function reel()
    {
        return $this->belongsTo(Reel::class);
    }

    public function toApiArray(): array
    {
        return [
            'id' => (string) $this->id,
            'body' => $this->body,
            'author' => $this->user?->name ?? 'Chefni user',
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
