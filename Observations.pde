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
    float dayX, dayY;   // position in the calendar view
    float tx, ty;       // target: where the block is heading
    float w;      // size (diameter)
    color c;      // colour

    Observation(String[] data) {
        this.date = LocalDate.parse(formatDate(data[0]));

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
        // Map focus value (1-5) to a color gradient
        if (focusvalue <= 1) {
            c = color(150, 20, 30);      // dark red     = 1, very low
        } else if (focusvalue == 2) {
            c = color(230, 80, 50);      // orange-red   = 2, low
        } else if (focusvalue == 3) {
            c = color(245, 185, 40);     // amber        = 3, medium
        } else if (focusvalue == 4) {
            c = color(120, 190, 70);     // light green  = 4, high
        } else {
            c = color(20, 110, 50);      // dark green   = 5, very high
        }   
        dayX = x;
        dayY = y;
        tx = x;
        ty = y;
    
    }

    // which column this block goes in, for compare view v (1 to 4)
    int groupFor(int v) {
        if (v == 1){
            if (totalMinutes < 12 * 60) {
                return 0; // morning
            } else {
                return 1; // afternoon
            }
        } 
        if (v == 2){
            if (caffeine.equals("c+")) {
                return 0; // coffee
            } else {
                return 1; // none
            }
        } 
        if (v == 3){
            if (moved.equals("m+")) {
                return 0; // moved
            } else {
                return 1; // not moved
            }
        } 

        int count = int(distractions.substring(1));   // "d2" becomes 2
        if (count == 0){
            return 0;   // column 0: no distractions
        }
                               
        if (count == 1){
            return 1;                     // column 1: one distraction
        } 
        return 2;                                     // column 2: two or more
    }

    // jump to the target position
    void move() {
        x = tx;
        y = ty;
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
        float gap = 5;
        float startX = x - ((ticks - 1) * (gap / 2));
        stroke(40);
        strokeWeight(1.5);
        for (int curTick = 0; curTick < ticks; curTick++) {
            float tickX = startX + (curTick * gap);   // centred under the circle, 5 px apart
            // draw the tick mark
            line(tickX, y + (w / 2) + 3, tickX, y + (w / 2) + 8);
        }

    }
}