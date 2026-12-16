import processing.serial.*; // imports library for serial communication
import java.awt.event.KeyEvent; // imports library for reading the data from the serial port
import java.io.IOException;

Serial myPort; // defines Object Serial

// defines variables
String angle = "";
String distance = "";
String data = "";
String noObject;
float pixsDistance;
int iAngle, iDistance;
int index1 = 0;
int index2 = 0;
PFont orcFont;
// CONTROLE DE DESAPARECIMENTO DAS LINHAS
int fadeSpeed = 10;  // Quanto maior, mais rápido some (1 = lento, 20 = rápido)
int lineLifetime = 750; // Tempo de vida em milissegundos (opcional)

// ==============================================
// CONFIGURAÇÃO INICIAL
// ==============================================

void setup() {
  size(1200, 700);
  smooth();
  
  // LISTA PORTAS PARA DEBUG
  printArray(Serial.list());
  
  // ALTERE O INDICE SE NECESSARIO
  // Velocidade alterada para 9600 (igual ao Arduino)
  myPort = new Serial(this, Serial.list()[4], 9600);
  myPort.bufferUntil('.');
  
  println("Conectado na porta: " + Serial.list()[4]);
  println("Velocidade: 9600 baud");
  println("Aguardando dados do radar...");
}

// ==============================================
// DESENHO PRINCIPAL
// ==============================================

void draw() {
  fill(98, 245, 31);
  
  // ==========================================
  // CONTROLE DO FADE (DESAPARECIMENTO)
  // ==========================================
  noStroke();
  fill(0, fadeSpeed);  // ← USA A VARIÁVEL fadeSpeed
  rect(0, 0, width, height - height * 0.065);
  
  fill(98, 245, 31);
  drawRadar();
  drawLine();
  drawObject();
  drawText();
}

// ==============================================
// LEITURA DA SERIAL
// ==============================================

void serialEvent(Serial myPort) {
  // reads the data from the Serial Port up to the character '.'
  data = myPort.readStringUntil('.');
  
  if (data != null) {
    data = data.substring(0, data.length() - 1);
    
    index1 = data.indexOf(","); // find the character ','
    
    if (index1 != -1) {
      angle = data.substring(0, index1);
      distance = data.substring(index1 + 1, data.length());
      
      // converts the String variables into Integer
      iAngle = int(angle);
      iDistance = int(distance);
      
      // Debug (opcional - descomente para testar)
      // println("Angulo: " + iAngle + " Distancia: " + iDistance + " cm");
    }
  }
}

// ==============================================
// DESENHA O RADAR (ARCS E LINHAS)
// ==============================================

void drawRadar() {
  pushMatrix();
  translate(width / 2, height - height * 0.074); // moves the starting coordinates to new location
  noFill();
  strokeWeight(2);
  stroke(98, 245, 31);
  
  // draws the arc lines
  arc(0, 0, (width - width * 0.0625), (width - width * 0.0625), PI, TWO_PI);
  arc(0, 0, (width - width * 0.27), (width - width * 0.27), PI, TWO_PI);
  arc(0, 0, (width - width * 0.479), (width - width * 0.479), PI, TWO_PI);
  arc(0, 0, (width - width * 0.687), (width - width * 0.687), PI, TWO_PI);
  
  // draws the angle lines (ajustado para o range 15-165)
  line(-width / 2, 0, width / 2, 0);
  line(0, 0, (-width / 2) * cos(radians(30)), (-width / 2) * sin(radians(30)));
  line(0, 0, (-width / 2) * cos(radians(60)), (-width / 2) * sin(radians(60)));
  line(0, 0, (-width / 2) * cos(radians(90)), (-width / 2) * sin(radians(90)));
  line(0, 0, (-width / 2) * cos(radians(120)), (-width / 2) * sin(radians(120)));
  line(0, 0, (-width / 2) * cos(radians(150)), (-width / 2) * sin(radians(150)));
  line((-width / 2) * cos(radians(30)), 0, width / 2, 0);
  
  popMatrix();
}

// ==============================================
// DESENHA O OBJETO DETECTADO (LINHA VERMELHA)
// ==============================================

void drawObject() {
  pushMatrix();
  translate(width / 2, height - height * 0.074);
  strokeWeight(9);
  stroke(255, 10, 10); // red color
  
  // CORREÇÃO: Converte distância de cm para pixels (ajustado para 40cm max)
  // O sensor pode medir até ~400cm, mas o radar mostra apenas até 40cm
  float maxDistancia = 40; // Distância máxima visível no radar (cm)
  
  if (iDistance < maxDistancia && iDistance > 0) {
    // Converte a distância para pixels (escala até 40cm)
    pixsDistance = map(iDistance, 0, maxDistancia, 0, (width - width * 0.687) / 2);
    
    // draws the object according to the angle and the distance
    line(pixsDistance * cos(radians(iAngle)), -pixsDistance * sin(radians(iAngle)),
         (width - width * 0.505) * cos(radians(iAngle)), -(width - width * 0.505) * sin(radians(iAngle)));
  }
  popMatrix();
}

// ==============================================
// DESENHA A LINHA VERDE (FEIXE DO RADAR)
// ==============================================

void drawLine() {
  pushMatrix();
  strokeWeight(9);
  stroke(30, 250, 60);
  translate(width / 2, height - height * 0.074);
  
  // CORREÇÃO: Verifica se o ângulo está dentro do range do servo (15-165)
  if (iAngle >= 15 && iAngle <= 165) {
    line(0, 0, (height - height * 0.12) * cos(radians(iAngle)), 
         -(height - height * 0.12) * sin(radians(iAngle)));
  }
  popMatrix();
}

// ==============================================
// DESENHA TEXTOS NA TELA
// ==============================================

void drawText() {
  pushMatrix();
  
  // Determina se objeto está no range
  if (iDistance > 40 || iDistance <= 0) {
    noObject = "Out of Range";
  } else {
    noObject = "In Range";
  }
  
  // Fundo preto para área de texto
  fill(0, 0, 0);
  noStroke();
  rect(0, height - height * 0.0648, width, height);
  
  // Textos das distâncias
  fill(98, 245, 31);
  textSize(25);
  text("10cm", width - width * 0.3854, height - height * 0.0833);
  text("20cm", width - width * 0.281, height - height * 0.0833);
  text("30cm", width - width * 0.177, height - height * 0.0833);
  text("40cm", width - width * 0.0729, height - height * 0.0833);
  
  // Título e informações principais
  textSize(40);
  text("RADAR SONAR HC-SR04", width - width * 0.875, height - height * 0.0277);
  text("Angle: " + iAngle + "°", width - width * 0.48, height - height * 0.0277);
  text("Dist.:   ", width - width * 0.26, height - height * 0.0277);
  
  // Mostra a distância se estiver no range
  if (iDistance < 40 && iDistance > 0) {
    fill(255, 100, 0);
    text("        " + iDistance + " cm", width - width * 0.225, height - height * 0.0277);
  } else {
    fill(255, 0, 0);
    text("        --- cm", width - width * 0.225, height - height * 0.0277);
  }
  
  // Status do objeto
  textSize(25);
  if (iDistance < 40 && iDistance > 0) {
    fill(0, 255, 0);
    text("STATUS: " + noObject, width - width * 0.48, height - height * 0.01);
  } else {
    fill(255, 0, 0);
    text("STATUS: " + noObject, width - width * 0.48, height - height * 0.01);
  }
  
  // Reset fill para verde
  fill(98, 245, 60);
  
  // ÂNGULOS (ajustado para o range 15-165)
  textSize(25);
  fill(98, 245, 60);
  
  // 30°
  translate((width - width * 0.4994) + width / 2 * cos(radians(30)), 
            (height - height * 0.0907) - width / 2 * sin(radians(30)));
  rotate(-radians(-60));
  text("30°", 0, 0);
  resetMatrix();
  
  // 60°
  translate((width - width * 0.503) + width / 2 * cos(radians(60)), 
            (height - height * 0.0888) - width / 2 * sin(radians(60)));
  rotate(-radians(-30));
  text("60°", 0, 0);
  resetMatrix();
  
  // 90°
  translate((width - width * 0.507) + width / 2 * cos(radians(90)), 
            (height - height * 0.0833) - width / 2 * sin(radians(90)));
  rotate(radians(0));
  text("90°", 0, 0);
  resetMatrix();
  
  // 120°
  translate(width - width * 0.513 + width / 2 * cos(radians(120)), 
            (height - height * 0.07129) - width / 2 * sin(radians(120)));
  rotate(radians(-30));
  text("120°", 0, 0);
  resetMatrix();
  
  // 150°
  translate((width - width * 0.5104) + width / 2 * cos(radians(150)), 
            (height - height * 0.0574) - width / 2 * sin(radians(150)));
  rotate(radians(-60));
  text("150°", 0, 0);
  resetMatrix();
  
  // Instrução para screenshot
  fill(98, 245, 31);
  textSize(14);
  text("Pressione 'S' para Screenshot", width - 200, height - 10);
  
  popMatrix();
}

// ==============================================
// SCREENSHOT COM TECLA 'S'
// ==============================================

void keyPressed() {
  if (key == 's' || key == 'S') {
    String nomeArquivo = "radar_" + year() + "-" + nf(month(), 2) + "-" + nf(day(), 2) + "_" +
                         nf(hour(), 2) + "-" + nf(minute(), 2) + "-" + nf(second(), 2) + ".png";
    saveFrame(nomeArquivo);
    println("Screenshot salvo: " + nomeArquivo);
    
    // Feedback visual
    pushMatrix();
    fill(98, 245, 31);
    textSize(16);
    text("SCREENSHOT SALVO!", width / 2 - 80, height - 40);
    popMatrix();
  }
}
