import java.time.*;
import java.time.temporal.ChronoUnit;

String[] linesData;
LocalDate startDate;
String[] parsedRow;

Observation observationRow;
Observation[] observations;

boolean showKey = true;

void setup() {

  size(1000, 500);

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

  // For each observation, display the visual.
  for (int i = 0; i < observations.length; i++) {
    observations[i].setVisuals(lastDay, longestSession);
    //observations[i].display();
  }

  
}

void draw() {
  background(204);   // same grey as before; it clears the screen every frame
  for (int i = 0; i < observations.length; i++) {
    observations[i].display();
  }
  if (showKey) {
    drawKey();
  }
}

void keyPressed() {
  if (key == 'k' || key == 'K') {
    showKey = !showKey;   // flip: shown becomes hidden, hidden becomes shown
  }
}

void drawKey() {
  float kx = 20;          // top-left corner of the key box
  float ky = 20;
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
  text("left to right = day", kx + 15, ky + 50);
  text("top to bottom = start time, 08:00 to 20:00", kx + 15, ky + 68);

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