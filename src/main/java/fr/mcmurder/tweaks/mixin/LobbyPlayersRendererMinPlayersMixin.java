package fr.mcmurder.tweaks.mixin;

import com.llamalad7.mixinextras.injector.ModifyExpressionValue;
import dev.doctor4t.wathe.client.gui.LobbyPlayersRenderer;
import fr.mcmurder.tweaks.MinPlayers;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;

/** Client side: the lobby "ready players" counter shows 5 as the target, like the server. */
@Mixin(value = LobbyPlayersRenderer.class, remap = false)
public abstract class LobbyPlayersRendererMinPlayersMixin {
    @ModifyExpressionValue(method = "renderHud", at = @At(value = "FIELD", target = "Ldev/doctor4t/wathe/api/GameMode;minPlayerCount:I"))
    private static int mcmurder$minPlayers(int original) {
        return MinPlayers.adjust(original);
    }
}
