package fr.mcmurder.tweaks;

/** Minimum boarded players for the murder modes (Wathe's official value is 6). */
public final class MinPlayers {
    public static final int OFFICIAL = 6;
    public static final int VALUE = Integer.getInteger("mcmurder.minPlayers", 5);

    private MinPlayers() {}

    /** Wathe's murder and secret-murder modes use 6; other modes (lower minimums) are left untouched. */
    public static int adjust(int original) {
        return original == OFFICIAL ? Math.max(1, Math.min(VALUE, OFFICIAL)) : original;
    }
}
