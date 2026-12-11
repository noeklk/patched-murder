package fr.mcmurder.tweaks.mixin;

import com.llamalad7.mixinextras.injector.ModifyExpressionValue;
import dev.doctor4t.wathe.game.GameFunctions;
import fr.mcmurder.tweaks.MinPlayers;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;

/** Server side: the start check (and its "not enough players" message) uses 5 instead of 6. */
@Mixin(value = GameFunctions.class, remap = false)
public abstract class GameFunctionsMinPlayersMixin {
    @ModifyExpressionValue(method = "startGame", at = @At(value = "FIELD", target = "Ldev/doctor4t/wathe/api/GameMode;minPlayerCount:I"))
    private static int mcmurder$minPlayers(int original) {
        return MinPlayers.adjust(original);
    }
}
