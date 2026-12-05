String[] linesData;
String[] parsedRow;
int startDay;   // first observation


Observation[] observations;

boolean showKey = true;
int view = 0;   // 0 = calendar, 1 to 4 = compare views

void setup() {

  size(1200, 700);

  linesData = loadStrings("data/observations.csv");

  // Remove the header line (-1)
  observations = new Observation[linesData.length-1];

  // Parse the CSV lines into Observation objects.
  // Start with 1 to skip header line
  for (int i = 1; i < linesData.length; i++) {
    parsedRow = split(linesData[i], ",");
    // observations is zero based - decrement i
    observations[i-1] = new Observation(parsedRow);
  }

  // Day number of the first observation, to count days from.
  startDay = observations[0].dayNumber;

  //Calculate days since start and total minutes for each observation.
  for (int i = 0; i < observations.length; i++) {
    observations[i].calculateDaysSinceStart(startDay);
    observations[i].calculateTotalMinutes();
  }

  //Calculate last day and longest session for scaling.
  int lastDay = 0;
  int longestSession = 0;

  for (int i = 0; i < observations.length; i++) {
    if (observations[i].daysSinceStart > lastDay) {
      lastDay = observations[i].daysSinceStart;
    }
    if (observations[i].minutes > longestSession) {
      longestSession = observations[i].minutes;          
    }
  }

  // Calculate each block's position, size and colour (just once, not every frame).
  for (int i = 0; i < observations.length; i++) {
    observations[i].setVisuals(lastDay, longestSession);
  }

  
}

void draw() {
  background(245, 238, 220);
  for (int i = 0; i < observations.length; i++) {
    observations[i].move();
    observations[i].display();
  }
  if (view > 0) {
    drawLabels(view);
  } else {
    // calendar view: a title that tells the viewer what to try
    noStroke();
    fill(30);
    textAlign(CENTER);
    textSize(18);
    text("Press 1, 2, 3 or 4 to compare what helps my focus  (0 = back to calendar)", width / 2, 30);
    textAlign(LEFT);
  }
  noStroke();
  fill(30);
  textSize(14);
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
    ky = height - 375;
  }
  float sx = kx + 30;     // x of the sample marks
  float tx = kx + 60;     // x of the text next to them
  float y;

  // white box
  stroke(60);
  strokeWeight(1);
  fill(255);
  rect(kx, ky, 300, 335);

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


  // module letter
  y = ky + 250;
  stroke(60);
  strokeWeight(1);
  fill(245, 185, 40);
  ellipse(sx, y, 16, 16);
  fill(30);
  textAlign(CENTER, CENTER);
  textSize(8);
  text("m", sx, y);
  textAlign(LEFT);
  textSize(12);
  text("letter = module: math java db sa", tx, y + 4);
  
  // phone square
  y = ky + 278;
  stroke(60);
  fill(150);
  ellipse(sx, y, 12, 12);
  stroke(40);
  fill(40);
  rect(sx - 1.5, y + 10, 3, 3);
  fill(30);
  text("square tick = distracted by phone", tx, y + 4);

  // reward star
  y = ky + 306;
  stroke(60);
  fill(150);
  ellipse(sx, y, 12, 12);
  fill(30);
  textAlign(CENTER, CENTER);
  textSize(18);
  text("*", sx + 10, y - 4);
  textSize(12);
  textAlign(LEFT);
  text("star = reward after", tx, y + 4);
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
    // round(average * 10) / 10.0 keeps 1 decimal place (3.47 becomes 3.5)
    text("average focus " + round(average * 10) / 10.0, lx, 77);
  }

  // focus rows on the left: f5 at the top, f1 at the bottom
  textSize(12);
  for (int f = 1; f <= 5; f++) {
    float rowY = 110 + (5 - f) * 130 + 4;
    fill(30);
    text("f" + f, 20, rowY);

    // count the blocks with this focus; an empty row gets a note instead
    int count = 0;
    for (int i = 0; i < observations.length; i++) {
      if (observations[i].focusvalue == f) {
        count++;
      }
    }
    if (count == 0) {
      fill(140);
      text("never rated " + f + " in any block", 80, rowY);
    }
  }
}
