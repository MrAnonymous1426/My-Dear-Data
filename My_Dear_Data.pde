import java.time.*;
import java.time.temporal.ChronoUnit;

String[] linesData;
LocalDate startDate;
String[] parsedRow;

Observation[] observations;

boolean showKey = true;
int view = 0;   // 0 = calendar, 1 to 4 = compare views

void setup() {

  size(1200, 700);

  linesData = loadStrings("data/observations.csv");
  // Remove the header row from the data.
  linesData = subset(linesData, 1);

  observations = new Observation[linesData.length];

  // Parse the CSV lines into Observation objects.
  for (int i = 0; i < linesData.length; i++) {
    parsedRow = split(linesData[i], ",");
    observations[i] = new Observation(parsedRow);
  }

  // Get the first date in the data for calculating date differences.
  startDate = observations[0].date;

  //Calculate days since start and total minutes for each observation.
  for (int i = 0; i < observations.length; i++) {
    observations[i].calculateDaysSinceStart(startDate);
    observations[i].calculateTotalMinutes();
  }

  //Calculate last day and longest session for scaling.
  int lastDay = 0;
  int longestSession = 0;

  for (int i = 0; i < observations.length; i++) {
    lastDay = max(lastDay, observations[i].daysSinceStart);
    longestSession = max(longestSession, observations[i].minutes);
  }

  // Calculate each block's position, size and colour (just once, not every frame).
  for (int i = 0; i < observations.length; i++) {
    observations[i].setVisuals(lastDay, longestSession);
  }

  
}

void draw() {
  background(204);   // same grey as before; it clears the screen every frame
  for (int i = 0; i < observations.length; i++) {
    observations[i].move();
    observations[i].display();
  }
  if (view > 0) {
    drawLabels(view);
  }
  noStroke();
  fill(60);
  textSize(12);
  text("keys: 0 calendar, 1 morning/afternoon, 2 coffee, 3 moved, 4 distractions, k key, s save", 20, height - 12);
  if (showKey) {
    drawKey();
  }
}

void keyPressed() {
  if (key == 'k' || key == 'K') {
    showKey = !showKey;   // flip: shown becomes hidden, hidden becomes shown
  }
  if (key == 's' || key == 'S') {
    save("scamper/screenshot.png");
  }
  if (key == '0' || key == '1' || key == '2' || key == '3' || key == '4') {
    if (key == '0') {
      view = 0;
    } else if (key == '1') {
      view = 1;
    } else if (key == '2') {
      view = 2;
    } else if (key == '3') {
      view = 3;
    } else if (key == '4') {
      view = 4;
    }
    if (view == 0) {
      showCalendar();
    } else {
      showCompare(view);
    }
  }
}

void drawKey() {
  float kx = 20;          // calendar view? key box in the top-left
  float ky = 20;
  if (view > 0) {         // compare view? bottom-right, where there are no blocks
    kx = width - 320;
    ky = height - 290;
  }
  float sx = kx + 30;     // x of the sample marks
  float tx = kx + 60;     // x of the text next to them
  float y;

  // white box
  stroke(60);
  strokeWeight(1);
  fill(255);
  rect(kx, ky, 300, 250, 8);

  // title and axes
  noStroke();
  fill(30);
  textSize(14);
  text("KEY (press k to hide)", kx + 15, ky + 25);
  textSize(12);
  if (view == 0) {
    text("left to right = day", kx + 15, ky + 50);
    text("top to bottom = start time, 08:00 to 20:00", kx + 15, ky + 68);
  } else {
    text("columns = groups (see titles)", kx + 15, ky + 50);
    text("rows = focus, f5 at the top", kx + 15, ky + 68);
  }

  // size
  y = ky + 95;
  stroke(60);
  strokeWeight(1);
  fill(150);
  ellipse(sx - 8, y, 6, 6);
  ellipse(sx + 6, y, 18, 18);
  noStroke();
  fill(30);
  text("size = minutes studied", tx, y + 4);

  // colour
  y = ky + 125;
  stroke(60);
  fill(150, 20, 30);
  ellipse(sx - 20, y, 9, 9);
  fill(230, 80, 50);
  ellipse(sx - 10, y, 9, 9);
  fill(245, 185, 40);
  ellipse(sx, y, 9, 9);
  fill(120, 190, 70);
  ellipse(sx + 10, y, 9, 9);
  fill(20, 110, 50);
  ellipse(sx + 20, y, 9, 9);
  noStroke();
  fill(30);
  text("colour = focus 1 (red) to 5 (green)", tx, y + 4);

  // caffeine ring
  y = ky + 155;
  stroke(60);
  fill(150);
  ellipse(sx, y, 12, 12);
  noFill();
  stroke(90, 50, 20);
  strokeWeight(2);
  ellipse(sx, y, 19, 19);
  noStroke();
  fill(30);
  text("brown ring = caffeine before", tx, y + 4);

  // moved dot
  y = ky + 195;
  stroke(60);
  strokeWeight(1);
  fill(150);
  ellipse(sx, y, 12, 12);
  noStroke();
  fill(40);
  ellipse(sx, y - 16, 5, 5);
  fill(30);
  text("dot on top = moved/walked before", tx, y + 4);

  // distraction ticks
  y = ky + 222;
  stroke(60);
  fill(150);
  ellipse(sx, y, 12, 12);
  stroke(40);
  strokeWeight(1.5);
  line(sx - 2.5, y + 9, sx - 2.5, y + 14);
  line(sx + 2.5, y + 9, sx + 2.5, y + 14);
  noStroke();
  fill(30);
  text("ticks below = distractions (1 each)", tx, y + 4);
}

// calendar view: every block goes back to its original place
void showCalendar() {
  for (Observation o : observations) {
    o.tx = o.dayX;
    o.ty = o.dayY;
  }
}

// compare view v: one column per group, one row per focus level
void showCompare(int v) {
  for (int col = 0; col < 3; col++) {
    for (int f = 1; f <= 5; f++) {

      float startX = 80 + col * 380;        // left edge of this column
      float startY = 110 + (5 - f) * 130;   // top of this row (f5 at the top)
      float x = startX;
      float y = startY;

      for (Observation o : observations) {
        if (o.groupFor(v) == col && o.focusvalue == f) {
          o.tx = x;                         // put the block here
          o.ty = y;
          x = x + 24;                       // move right
          if (x >= startX + 15 * 24) {      // line full (15 blocks)?
            x = startX;                     //   back to the left
            y = y + 44;                     //   one line down
          }
        }
      }
    }
  }
}


// question, column titles (with count and average focus) and focus rows, for view v
void drawLabels(int v) {
  String question;
  String[] names;
  if (v == 1) {
    question = "Do I focus better in the morning?";
    names = new String[] {"morning, before 12:00", "afternoon"};
  } else if (v == 2) {
    question = "Do I focus better with coffee?";
    names = new String[] {"coffee before", "no coffee"};
  } else if (v == 3) {
    question = "Do I focus better after moving?";
    names = new String[] {"moved before", "did not move"};
  } else {
    question = "Do distractions lower my focus?";
    names = new String[] {"0 distractions", "1 distraction", "2 or more"};
  }

  noStroke();
  fill(30);

  // the question
  textAlign(CENTER);
  textSize(18);
  text(question, width / 2, 30);

  // one title per column, with how many blocks and their average focus
  textAlign(LEFT);
  for (int col = 0; col < names.length; col++) {
    int n = 0;
    float sum = 0;
    for (int i = 0; i < observations.length; i++) {
      if (observations[i].groupFor(v) == col) {
        n++;
        sum += observations[i].focusvalue;
      }
    }
    float lx = 66 + col * 380;    
    textSize(14);
    text(names[col] + " (" + n + " blocks)", lx, 60);
    textSize(12);
    float average = 0;
    if (n > 0) {
      average = sum / n;
    }
    text("average focus " + nf(average, 1, 1), lx, 77);
  }

  // focus rows on the left: f5 at the top, f1 at the bottom
  textSize(12);
  for (int f = 1; f <= 5; f++) {
    text("f" + f, 20, 110 + (5 - f) * 130 + 4);
  }
}
