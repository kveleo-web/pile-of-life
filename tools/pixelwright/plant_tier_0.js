// Pixelwright run_script: desk plant, tier 0 (collapsed). Three dead stems, one leaf on the desk.
k.rect(0, 0, 23, 31, "transparent", { filled: true });
k.rect(5, 20, 18, 23, "outline", { filled: true });
k.polygon([[6, 23], [17, 23], [15, 31], [8, 31]], "outline", { filled: true });
k.rect(6, 21, 17, 22, "warm.2", { filled: true });
k.polygon([[7, 23], [16, 23], [14, 30], [9, 30]], "warm.1", { filled: true });
k.line(7, 23, 16, 23, "warm.0");
k.shade({ form: "cylinder", colors: ["warm.0", "warm.1", "warm.2"], light: "top-left", area: { from: [7, 24], to: [16, 30] } });
k.line(8, 31, 15, 31, "outline");
k.line(7, 21, 16, 21, "plum.2");
k.curve([[10, 20], [9, 16], [7, 13]], "mood.6");
k.curve([[12, 20], [12, 15], [14, 11], [16, 12]], "mood.6");
k.curve([[14, 20], [16, 17], [18, 17]], "mood.6");
k.px(7, 12, "outline"); k.px(16, 13, "outline"); k.px(19, 18, "outline");
k.polygon([[17, 31], [19, 29], [22, 29], [20, 31]], "outline", { filled: true });
k.line(18, 30, 20, 30, "mood.3");
