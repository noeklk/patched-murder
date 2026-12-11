package fr.mcmurder.tweaks.mixin;

import dev.doctor4t.wathe.client.gui.screen.ingame.LimitedInventoryScreen;
import net.minecraft.client.gui.Element;
import net.minecraft.client.gui.screen.Screen;
import net.minecraft.client.gui.widget.ClickableWidget;
import net.minecraft.text.Text;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

/**
 * Client side: Wathe lays the killer shop out as ONE row (12 items, ~450px wide) that runs off narrow windows or
 * large GUI scales. After Wathe builds the screen, move its own shop buttons into a centred grid above the
 * inventory bar. Buttons keep their item and purchase index: only their position changes.
 */
@Mixin(LimitedInventoryScreen.class)
public abstract class ShopGridMixin extends Screen {
    private static final int PREFERRED_COLUMNS = 6;
    private static final int COLUMN_SPACING = 38;  // as Wathe; slot frame is 30px wide, drawn from x - 7
    private static final int ROW_SPACING = 48;     // price label ~24px above the item + frame 23px below
    private static final int MARGIN = 4;

    protected ShopGridMixin(Text title) {
        super(title);
    }

    @Inject(method = "init", at = @At("TAIL"))
    private void mcmurder$layoutShopAsGrid(CallbackInfo ci) {
        List<LimitedInventoryScreen.StoreItemWidget> buttons = new ArrayList<>();
        for (Element element : this.children()) {
            if (element instanceof LimitedInventoryScreen.StoreItemWidget button) buttons.add(button);
        }
        int count = buttons.size();
        if (count < 2) return; // not a killer (no shop) or nothing to arrange
        buttons.sort(Comparator.comparingInt(ClickableWidget::getX)); // Wathe adds them left to right in shop order

        // Wathe places its single row at (inventory top - 46); the grid's bottom row sits at (inventory top - 32).
        int bottomRowY = buttons.get(0).getY() + 14;
        int fitColumns = Math.max(1, (this.width - 2 * MARGIN - 30) / COLUMN_SPACING + 1);
        int fitRows = Math.max(1, (bottomRowY - 24) / ROW_SPACING + 1);
        int neededColumns = (count + fitRows - 1) / fitRows;
        int columns = Math.min(fitColumns, Math.max(neededColumns, Math.min(count, PREFERRED_COLUMNS)));
        int rows = (count + columns - 1) / columns;

        for (int i = 0; i < count; i++) {
            int row = i / columns;
            int column = i % columns;
            int itemsInRow = Math.min(columns, count - row * columns);
            int rowStartX = this.width / 2 - itemsInRow * COLUMN_SPACING / 2 + 9;
            buttons.get(i).setPosition(rowStartX + COLUMN_SPACING * column, bottomRowY - (rows - 1 - row) * ROW_SPACING);
        }
    }
}
