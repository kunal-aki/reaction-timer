import processing.serial.*;
import java.util.ArrayList;

// =====================================
// SERIAL CONNECTION
// =====================================

Serial arduino;

int portIndex = 0;
int baudRate = 9600;

boolean connected = false;

// =====================================
// GAME DATA
// =====================================

String gameStatus = "DISCONNECTED";
String statusMessage = "Connect your Arduino";

int latestReaction = 0;
int bestReaction = 0;

float averageReaction = 0;

int attempts = 0;
int falseStarts = 0;

ArrayList<Integer> reactionHistory =
  new ArrayList<Integer>();

int maxHistory = 20;

// =====================================
// COLORS
// =====================================

color backgroundColor = color(15, 19, 29);
color panelColor = color(25, 31, 45);

color whiteColor = color(240, 244, 250);
color mutedColor = color(145, 158, 180);

color greenColor = color(65, 220, 155);
color redColor = color(255, 95, 105);
color yellowColor = color(255, 195, 85);
color blueColor = color(90, 160, 255);


// =====================================
// SETUP
// =====================================

void setup() {

  size(1100, 760);

  smooth(4);

  surface.setTitle("Reaction Time Tester");

  textFont(createFont("Arial", 15));

  connectArduino();

}


// =====================================
// CONNECT TO ARDUINO
// =====================================

void connectArduino() {

  println("Available serial ports:");

  println(Serial.list());

  if (Serial.list().length > portIndex) {

    try {

      arduino = new Serial(
        this,
        Serial.list()[portIndex],
        baudRate
      );

      arduino.bufferUntil('\n');

      connected = true;

      gameStatus = "WAITING";

      statusMessage =
        "Press the button to begin";

      println("Arduino connected!");

    }

    catch(Exception e) {

      connected = false;

      gameStatus = "DISCONNECTED";

      statusMessage = "Connection failed";

      println("Connection error: " + e);

    }

  }

  else {

    connected = false;

    gameStatus = "DISCONNECTED";

    statusMessage = "No serial port found";

  }

}


// =====================================
// RECEIVE SERIAL DATA
// =====================================

void serialEvent(Serial port) {

  String incoming = port.readStringUntil('\n');

  if (incoming == null) {
    return;
  }

  incoming = trim(incoming);

  println("Arduino: " + incoming);

  String[] data = split(incoming, ',');

  if (data.length == 0) {
    return;
  }


  // GAME STATUS

  if (data[0].equals("STATUS")) {

    if (data.length > 1) {

      gameStatus = data[1];

      if (gameStatus.equals("WAITING")) {

        statusMessage =
          "Press the button to begin";

      }

      else if (gameStatus.equals("GET_READY")) {

        statusMessage = "Get ready...";

      }

      else if (gameStatus.equals("GO")) {

        statusMessage =
          "PRESS THE BUTTON NOW!";

      }

    }

  }


  // REACTION TIME RESULT

  else if (data[0].equals("RESULT")) {

    if (data.length > 1) {

      try {

        latestReaction =
          Integer.parseInt(data[1]);

        attempts++;

        reactionHistory.add(latestReaction);

        if (reactionHistory.size() > maxHistory) {

          reactionHistory.remove(0);

        }

        if (bestReaction == 0 ||
            latestReaction < bestReaction) {

          bestReaction = latestReaction;

        }

        calculateAverage();

      }

      catch(Exception e) {

        println("Invalid reaction result");

      }

    }

  }


  // FALSE START

  else if (data[0].equals("FALSE_START")) {

    falseStarts++;

    statusMessage =
      "False start! Try again";

  }

}


// =====================================
// CALCULATE AVERAGE
// =====================================

void calculateAverage() {

  if (reactionHistory.size() == 0) {

    averageReaction = 0;

    return;

  }

  float total = 0;

  for (int value : reactionHistory) {

    total += value;

  }

  averageReaction =
    total / reactionHistory.size();

}


// =====================================
// MAIN DRAW
// =====================================

void draw() {

  background(backgroundColor);

  drawHeader();

  drawStatusPanel();

  drawMetricCards();

  drawGraph();

  drawFooter();

}


// =====================================
// HEADER
// =====================================

void drawHeader() {

  fill(whiteColor);

  textSize(27);

  textAlign(LEFT, CENTER);

  text(
    "REACTION TIME TESTER",
    35,
    42
  );

  fill(mutedColor);

  textSize(13);

  text(
    "ARDUINO UNO R3 / LIVE PERFORMANCE MONITOR",
    36,
    72
  );

  fill(connected ? greenColor : redColor);

  circle(width - 175, 45, 11);

  fill(whiteColor);

  textSize(13);

  textAlign(LEFT, CENTER);

  text(
    connected ?
    "ARDUINO CONNECTED" :
    "DISCONNECTED",
    width - 160,
    45
  );

  stroke(55, 65, 85);

  line(35, 98, width - 35, 98);

}


// =====================================
// STATUS PANEL
// =====================================

void drawStatusPanel() {

  noStroke();

  fill(panelColor);

  rect(
    35,
    120,
    width - 70,
    175,
    16
  );

  fill(mutedColor);

  textSize(13);

  textAlign(CENTER, CENTER);

  text(
    "CURRENT GAME STATUS",
    width/2,
    151
  );

  color statusColor = mutedColor;

  if (gameStatus.equals("WAITING")) {

    statusColor = blueColor;

  }

  else if (gameStatus.equals("GET_READY")) {

    statusColor = yellowColor;

  }

  else if (gameStatus.equals("GO")) {

    statusColor = greenColor;

  }

  else if (gameStatus.equals("DISCONNECTED")) {

    statusColor = redColor;

  }

  fill(statusColor);

  textSize(37);

  String displayStatus = gameStatus;

  if (gameStatus.equals("GET_READY")) {

    displayStatus = "GET READY";

  }

  text(
    displayStatus,
    width/2,
    207
  );

  fill(whiteColor);

  textSize(15);

  text(
    statusMessage,
    width/2,
    255
  );

}


// =====================================
// METRIC CARDS
// =====================================

void drawMetricCards() {

  float gap = 15;

  float cardWidth =
    (width - 70 - gap * 3) / 4;

  float cardY = 320;

  drawMetric(
    35,
    cardY,
    cardWidth,
    "LATEST REACTION",
    latestReaction == 0 ?
    "--" : latestReaction + " ms",
    blueColor
  );

  drawMetric(
    35 + cardWidth + gap,
    cardY,
    cardWidth,
    "PERSONAL BEST",
    bestReaction == 0 ?
    "--" : bestReaction + " ms",
    greenColor
  );

  drawMetric(
    35 + (cardWidth + gap) * 2,
    cardY,
    cardWidth,
    "AVERAGE TIME",
    attempts == 0 ?
    "--" : nf(averageReaction, 0, 0) + " ms",
    yellowColor
  );

  drawMetric(
    35 + (cardWidth + gap) * 3,
    cardY,
    cardWidth,
    "TOTAL ATTEMPTS",
    str(attempts),
    whiteColor
  );

}


void drawMetric(
  float x,
  float y,
  float w,
  String heading,
  String value,
  color accent
) {

  noStroke();

  fill(panelColor);

  rect(x, y, w, 115, 13);

  fill(mutedColor);

  textSize(12);

  textAlign(LEFT, CENTER);

  text(
    heading,
    x + 15,
    y + 25
  );

  fill(accent);

  textSize(23);

  text(
    value,
    x + 15,
    y + 69
  );

}


// =====================================
// REACTION TIME GRAPH
// =====================================

void drawGraph() {

  float x = 35;
  float y = 465;

  float w = width - 70;
  float h = 235;

  noStroke();

  fill(panelColor);

  rect(x, y, w, h, 15);

  fill(whiteColor);

  textSize(16);

  textAlign(LEFT, CENTER);

  text(
    "REACTION TIME HISTORY",
    x + 20,
    y + 25
  );

  fill(mutedColor);

  textSize(11);

  text(
    "LATEST " + reactionHistory.size() + " ATTEMPTS",
    x + w - 165,
    y + 25
  );

  float graphX = x + 60;
  float graphY = y + 65;

  float graphW = w - 90;
  float graphH = 125;


  // GRID

  stroke(55, 65, 85);

  strokeWeight(1);

  for (int i = 0; i <= 4; i++) {

    float lineY =
      graphY + i * graphH / 4;

    line(
      graphX,
      lineY,
      graphX + graphW,
      lineY
    );

  }


  // EMPTY GRAPH

  if (reactionHistory.size() == 0) {

    fill(mutedColor);

    noStroke();

    textAlign(CENTER, CENTER);

    textSize(14);

    text(
      "Complete an attempt to see your results",
      graphX + graphW/2,
      graphY + graphH/2
    );

    return;

  }


  // GRAPH SCALE

  int maximum = 500;

  for (int value : reactionHistory) {

    if (value > maximum) {

      maximum = value;

    }

  }

  maximum =
    ((maximum + 99) / 100) * 100;


  // AXIS LABELS

  fill(mutedColor);

  textSize(10);

  textAlign(RIGHT, CENTER);

  for (int i = 0; i <= 4; i++) {

    int value =
      maximum - (maximum * i / 4);

    text(
      value + " ms",
      graphX - 10,
      graphY + i * graphH / 4
    );

  }


  // GRAPH LINE

  stroke(blueColor);

  strokeWeight(3);

  noFill();

  beginShape();

  for (int i = 0;
       i < reactionHistory.size();
       i++) {

    float px = graphX;

    if (reactionHistory.size() > 1) {

      px += i * graphW /
        (reactionHistory.size() - 1);

    }

    float py = graphY + graphH -
      (reactionHistory.get(i) /
      (float)maximum) * graphH;

    vertex(px, py);

  }

  endShape();


  // GRAPH POINTS

  noStroke();

  for (int i = 0;
       i < reactionHistory.size();
       i++) {

    float px = graphX;

    if (reactionHistory.size() > 1) {

      px += i * graphW /
        (reactionHistory.size() - 1);

    }

    float py = graphY + graphH -
      (reactionHistory.get(i) /
      (float)maximum) * graphH;

    fill(blueColor);

    circle(px, py, 9);

  }


  // X AXIS

  fill(mutedColor);

  textAlign(CENTER, CENTER);

  textSize(11);

  text(
    "ATTEMPT NUMBER",
    graphX + graphW/2,
    graphY + graphH + 25
  );

}


// =====================================
// FOOTER
// =====================================

void drawFooter() {

  fill(mutedColor);

  textAlign(LEFT, CENTER);

  textSize(11);

  text(
    "SYSTEM: ARDUINO UNO R3 | SERIAL: 9600 BAUD",
    35,
    735
  );

  textAlign(RIGHT, CENTER);

  text(
    "FALSE STARTS: " + falseStarts,
    width - 35,
    735
  );

}

