class Observation{
    String date;
    int dayNumber;   // days counted from 1 October (21/10 = 21, 22/10 = 22 ...)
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
    float tx, ty;       // target: where the block is drawn in the current view
    float jx, jy;       // small random offset, so the blocks look placed by hand
    float w;      // size (diameter)
    color c;      // colour

    Observation(String[] data) {
        this.date = data[0];
        String[] dayMonth = split(this.date, "/");   // "21/10" becomes {"21", "10"}
        int day = int(dayMonth[0]);
        int month = int(dayMonth[1]);

        // Days since 1 October: 1 October = 1, 2 October = 2, ..., 31 October = 31, 1 November = 32, ...
        if (month == 10) {
            this.dayNumber = day;
        } else if (month == 11) {
            this.dayNumber = 31 + day;        // after all 31 days of October
        } else {
            this.dayNumber = 31 + 30 + day;   // after October and November's 30 days
        }

        this.startHour = data[1];
        this.minutes = int(data[2]);
        this.module = data[3];
        this.type = data[4];
        this.place = data[5];
        this.energy = data[6];
        this.focus = data[7];
        this.focusvalue = int(this.focus.substring(1));
        this.sleep = data[8];
        this.caffeine = data[9];
        this.moved = data[10];
        this.distractions = data[11];
        this.main_distraction = data[12];
        this.reward = data[13];
    }

    void calculateDaysSinceStart(int startDay) {
        // observations start in 21/October (start date)
        // suppose my day number is 21/October = 21, then daysSinceStart = 21 - 21 + 1 = 1
        // suppose my day number is 31/October = 31, then daysSinceStart = 31 - 21 + 1 = 11
        this.daysSinceStart = this.dayNumber - startDay + 1;   // first day = 1
    }
    
    void calculateTotalMinutes() {
        String[] timeParts = split(this.startHour, ":");   // "09:14" becomes {"09", "14"}
        int hours = int(timeParts[0]);
        int mins = int(timeParts[1]);
        this.totalMinutes = hours * 60 + mins;              // 09:14 becomes 554
    }

    void setVisuals(int lastDay, int maxMinutes) {
        x = map(daysSinceStart, 1, lastDay, 50, width - 50);   // left → right = day 1 → last day
        y = map(totalMinutes, 8 * 60, 20 * 60, 50, height-50);       // top → bottom = 08:00 → 20:00
        w = map(minutes, 0, maxMinutes, 4, 22);                // longer session = bigger circle
        // one colour for each focus value, 1 to 5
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
        // wobble
        jx = random(-2, 2);
        jy = random(-2, 2);
    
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

    // jump to the target position, plus the wobble
    void move() {
        x = tx + jx;
        y = ty + jy;
    }

    void display() {
        // dark outline
        stroke(60);
        strokeWeight(1);
        fill(c);
        ellipse(x, y, w, w);

        // module first letter inside circle
        if (focusvalue == 3) {
            fill(30);      // dark letter on amber
        } else {
            fill(255);     // white letter on red and green
        }
        textAlign(CENTER, CENTER);
        textSize(9);
        text(module.substring(0, 1), x, y);
        textAlign(LEFT);

        // caffeine? → coloured ring around the block
        if (caffeine.equals("c+")) {
            noFill();
            stroke(90, 50, 20);      
            strokeWeight(2);
            ellipse(x, y, w + 7, w + 7);
        }
        // caffeine ring? lift the dot and star a bit further out
        float lift = 5;
        if (caffeine.equals("c+")) {
            lift = 9;
        }
        // walked or exercised? dot on top
        if (moved.equals("m+")) {
            noStroke();
            fill(40);
            // y - (w / 2) is the top edge of the circle; lift moves the dot just above it
            ellipse(x, y - (w / 2) - lift, 5, 5);
        }
        // number of distractions → that many short ticks below the circle
        int ticks = int(distractions.substring(1));   // "d2" → 2
        float gap = 5;
        float startX = x - ((ticks - 1) * (gap / 2));
        stroke(40);
        strokeWeight(1.5);
        for (int curTick = 0; curTick < ticks; curTick++) {
            float tickX = startX + (curTick * gap);   // centred under the circle, 5 px apart
            if (main_distraction.equals("phone")) {
                fill(40);
                rect(tickX - 1.5, y + (w / 2) + 4, 3, 3);   // phone = small square
            } else {
                line(tickX, y + (w / 2) + 3, tickX, y + (w / 2) + 8);   // people = short line
            }
        }
        // reward after? → small star next to where the moved dot sits
        if (reward.equals("rew+")) {
            fill(30);
            textAlign(CENTER, CENTER);
            textSize(18);
            text("*", x + 7, y - (w / 2) - lift + 3);
            textAlign(LEFT);
        }
    }
}
