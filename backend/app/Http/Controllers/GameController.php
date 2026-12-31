<?php

namespace App\Http\Controllers;

use App\Helpers\ApiResponse;
use App\Models\Game;
use App\Services\AuditLogService;
use Illuminate\Http\Request;

class GameController extends Controller
{
    /** @var AuditLogService */
    protected $auditLog;

    public function __construct(AuditLogService $auditLog)
    {
        $this->auditLog = $auditLog;
    }

    public function index(Request $request)
    {
        $query = Game::query()->orderBy('sort_order')->orderBy('id');
        if (!$request->boolean('include_inactive', false)) {
            $query->where('is_active', true);
        }

        return ApiResponse::success($query->get(), 'Games retrieved.');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'slug' => 'required|string|max:60|unique:games,slug',
            'name_en' => 'required|string|max:120',
            'name_hi' => 'required|string|max:120',
            'description_en' => 'nullable|string|max:255',
            'description_hi' => 'nullable|string|max:255',
            'game_engine_type' => 'required|string|max:40',
            'config_json' => 'required|array',
            'icon_key' => 'nullable|string|max:60',
            'is_active' => 'nullable|boolean',
            'sort_order' => 'nullable|integer|min:0',
        ]);

        $game = Game::create($validated);
        $this->auditLog->record($request->user()->id, 'game.created', 'games', $game->id, null, $game->toArray(), $request);

        return ApiResponse::success($game, 'Game created.', 201);
    }

    public function update(Request $request, Game $game)
    {
        $validated = $request->validate([
            'name_en' => 'sometimes|string|max:120',
            'name_hi' => 'sometimes|string|max:120',
            'description_en' => 'nullable|string|max:255',
            'description_hi' => 'nullable|string|max:255',
            'game_engine_type' => 'sometimes|string|max:40',
            'config_json' => 'sometimes|array',
            'icon_key' => 'nullable|string|max:60',
            'is_active' => 'nullable|boolean',
            'sort_order' => 'nullable|integer|min:0',
        ]);

        $old = $game->toArray();
        $game->update($validated);
        $this->auditLog->record($request->user()->id, 'game.updated', 'games', $game->id, $old, $game->toArray(), $request);

        return ApiResponse::success($game, 'Game updated.');
    }
}
