class Observation{
    // date,start,minutes,module,type,place,energy,focus,sleep,caffeine,moved,distractions,main_distraction,reward
    LocalDate date;
    String startHour;
    int minutes;
    String module;
    String type;
    String place;
    String energy;
    String focus;
    String sleep;
    String caffeine;
    String moved;
    String distractions;
    String main_distraction;
    String reward;
    int daysSinceStart;
    int totalMinutes;
    int focusvalue;
    //Visualization
    float x, y;   // position on the canvas
    float w;      // size (diameter)
    color c;      // colour

    Observation(String[] data) {
        this.date = LocalDate.parse(formatDate(data[0]));
        // Para calcular o numero de dias desde a primeira data, faço data atual menos a primeira data e adiciono 1.

        this.startHour = trim(data[1]);
        this.minutes = Integer.parseInt(trim(data[2]));
        this.module = trim(data[3]);
        this.type = trim(data[4]);
        this.place = trim(data[5]);
        this.energy = trim(data[6]);
        this.focus = trim(data[7]);
        if (this.focus.charAt(0) != 'f'){
            println("Focus value: " + this.focus); // Debugging line to check the focus value
        }
        this.focusvalue = parseInt(this.focus.substring(1));
        this.sleep = trim(data[8]);
        this.caffeine = trim(data[9]);
        this.moved = trim(data[10]);
        this.distractions = trim(data[11]);
        this.main_distraction = trim(data[12]);
        this.reward = trim(data[13]);
    }

    String formatDate(String s) {
        int[] p = int(split(s, '/'));
        return "2026-" + nf(p[1], 2) + "-" + nf(p[0], 2); 
    }

    void calculateDaysSinceStart(LocalDate startDate) {
        this.daysSinceStart = (int)ChronoUnit.DAYS.between(startDate, this.date)+1;
    }

    void calculateTotalMinutes() {
        int[] timeParts = int(trim(split(this.startHour, ":")));
        this.totalMinutes = timeParts[0] * 60 + timeParts[1];
    }

    void setVisuals(int lastDay, int maxMinutes) {
        x = map(daysSinceStart, 1, lastDay, 50, width - 50);   // left → right = day 1 → last day
        y = map(totalMinutes, 8 * 60, 20 * 60, 50, height-50);       // top → bottom = 08:00 → 20:00
        w = map(minutes, 0, maxMinutes, 4, 22);                // longer session = bigger circle
        // red (low focus) → green (high focus)
        // Map focus value (1-5) to a color gradient
        c = lerpColor(color(220, 60, 60), color(60, 160, 90), map(this.focusvalue, 1, 5, 0, 1));         
    }

    void display() {
        // dark outline
        stroke(60);
        strokeWeight(1);
        // slightly transparent
        fill(c, 210);
        ellipse(x, y, w, w);
        // caffeine? → coloured ring around the block
        if (caffeine.equals("c+")) {
            noFill();
            stroke(90, 50, 20);      
            strokeWeight(2);
            ellipse(x, y, w + 7, w + 7);
        }
        // walked or exercised? dot on top
        if (moved.equals("m+")) {
            noStroke();
            fill(40);
            // y - (w / 2): the top edge of the circle
            // - 10 lifts the dot just above it
            ellipse(x, y - (w / 2) - 10, 5, 5);
        }
        // number of distractions → that many short ticks below the circle
        int ticks = int(distractions.substring(1));   // "d2" → 2
        int gap = 5;
        float startX = x - ((ticks - 1) * (gap / 2));
        stroke(40);
        strokeWeight(1.5);
        for (int curTick = 0; curTick < ticks; curTick++) {
            float tx = startX + (curTick * gap);   // centred under the circle, 5 px apart
            // draw the tick mark
            line(tx, y + (w / 2) + 3, tx, y + (w / 2) + 8);
        }

    }
}