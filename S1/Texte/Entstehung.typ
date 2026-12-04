#import "@local/templat-projektarbeit:0.1.22": *

// ============================================================================
// Kapitel: Entstehung und Konzept der Simulation
// Belege für Ablauf, Zahlen und Begründungen:
//   MATLAB_ASM_Bausteine/doku/SPEC.md        Bestandsaufnahme Prototyp (Abschn. 1, 3.6),
//                                            Abdeckung Folien (5), Varianten (7),
//                                            offene Punkte (8), Änderungen je Phase (9-13)
//   MATLAB_ASM_Bausteine/doku/VALIDIERUNG.md Laufprotokoll Abschlussprüfung (Abschn. 0),
//                                            Befunde Überarbeitung (2), frühere Befunde (7)
//   MATLAB_ASM_Bausteine/doku/ANLEITUNG.md   Bedienoberfläche, Tests, Kompatibilität
//   Prototyp V3: Google Drive „Seminararbeit 1/Prototyp“ (Readme.txt, START_ASM.m)
// Abbildung: Bilder/Entstehung/asmapp_bedienoberflaeche.png
//   (Kopie aus MATLAB_ASM_Bausteine/export)
// ============================================================================

// Blocksatz in schmalen Tabellenspalten abschalten (gilt nur für dieses Kapitel)
#show table: set par(justify: false)

= Entstehung und Konzept der Simulation <kap:entstehung>

Das Simulationsprogramm, auf dem diese Arbeit aufbaut, ist nicht in einem Zug entstanden. Am Anfang stand ein Prototyp, der die Vorgänge aus dem Vorlesungsskript mit einfachen Mitteln nachrechnete. Aus seinen Grenzen ergaben sich die Anforderungen an eine Neukonzeption als Bausteinbibliothek für Simulink und Simscape, die anschließend in mehreren Phasen umgesetzt wurde (@tab:zeitplan). Dieses Kapitel zeichnet den Weg nach und begründet die wesentlichen Entwurfsentscheidungen. Es soll nachvollziehbar machen, warum das Programm seine heutige Form hat.

#figure(
  placement: auto, // als Gleitobjekt, damit Seite 15 nicht leer bleibt
  caption: [Entstehung des Simulationsprogramms im Überblick],
  table(
    columns: (auto, auto, 1fr),
    inset: 6pt,
    align: (left + horizon, left + horizon, left + horizon),
    fill: (_, y) => if y == 0 { luma(220) } else { white },
    table.header([*Zeitraum*], [*Schritt*], [*Inhalt und Ergebnis*]),
    [Okt. 2026], [Einarbeitung], [Sichtung der Vorlesungsunterlagen, Anlage der Projektablage],
    [bis Ende Okt. 2026], [Prototyp V1, V2], [Teil A (Leiterschleife) und Teil B (Hochlauf nach Kloss) in Simulink, Auswertung mit Plausibilitätsprüfungen, Animation des Rotorquerschnitts; Teil C (Referenz mit Simscape Electrical)],
    [Anfang Nov. 2026], [Prototyp V3], [Bedienfenster, Lauffähigkeit in MATLAB Online],
    [13.11.2026], [Phase 0], [Bestandsaufnahme des Prototyps, Spezifikation der Bausteinbibliothek, Machbarkeitstest der Luftspalt-Domäne],
    table.cell(rowspan: 5)[13.11. bis \ 23.11.2026],
    [Phase 1], [Gerüst: Ordnerstruktur, Bausteinkatalog, Bibliothek mit Platzhalterblöcken, Konventionen, erste Tests],
    [Phase 2], [Motor: Luftspalt-Domäne, Stator, Luftspalt-Drehfeld, Käfigläufer, Baustein „ASM Standard“; Vergleich mit #acr("ESB") und Referenzmaschine],
    [Phase 3], [Netz, Mechanik, Messgeräte und Referenzbausteine; Beispielmodelle für Hochlauf und Modellvergleich],
    [Phase 4], [Didaktik-Bausteine und Folienbilder; alle Lücken bei der Abdeckung der Folien 16--30 geschlossen],
    [Bedienoberfläche], [Anwendung ASMApp für Simulation und Auswertung ohne Simulink-Kenntnisse],
    [26.11.2026], [Überarbeitung], [Programmcode auf Englisch, Simulation ohne Oberfläche, feste Definitionen der Kennzahlen, fachliche Testfälle, abschließende Prüfung des Gesamtstands],
  ),
) <tab:zeitplan>
// TODO: Zeitangaben prüfen (abgeleitet aus Dateidaten im Drive-Ordner „Prototyp“,
// Stand der SPEC.md und Commit vom 23.11.2026; Überarbeitung: Commits 0d5d382 und 0b70caf
// sowie VALIDIERUNG.md, Abschn. 2, alle vom 26.11.2026).

== Ausgangslage und Zielsetzung <sec:ausgangslage>

Thema der Arbeit ist die Simulation des Drehstrom-Asynchronmotors mit Käfigläufer in MATLAB. Fachliche Grundlage sind die Vorlesungsskripte „DS-Asynchron-Motor“ und „Drehstrom & Drehfeld“ @densborn_asm @densborn_drehfeld. Im Mittelpunkt stehen die Folien 16 bis 30 des Asynchronmotor-Skripts. Sie erklären Induktion, Stromrichtung und Kraftbildung an einer Leiterschleife aus zwei Rotorstäben in einer Folge von Einzelbildern, in denen das Drehfeld jeweils um $30 degree$ weitergedreht ist (@sec:leiterschleife). In der Aufgabenstellung war außerdem der Simulink-Block „Asynchronous Machine SI Units“ aus der Erweiterung Specialized Power Systems genannt.
// TODO: Kernpunkte bzw. Wortlaut der Aufgabenstellung und Datum der Themenvergabe ergänzen.

Daraus ergaben sich zwei Ziele, die das Programm von Anfang an verbinden sollte:

+ *Anschauung:* Die Zustände, die das Skript als Standbilder zeigt, sollen als zusammenhängender Vorgang simuliert, animiert und als Abbildungen im Stil der Folien exportiert werden können.
+ *Betriebsverhalten:* Das Verhalten des ganzen Motors am Netz, also Hochlauf, Arbeitspunkt und Reaktion auf Laststöße, soll quantitativ richtig wiedergegeben werden.

== Erster Ansatz: der Prototyp <sec:prototyp>

Zunächst entstand ein Prototyp, der in drei Versionen weiterentwickelt wurde. Er behandelte die beiden Ziele in getrennten Teilen:

- *Teil A -- Leiterschleife:* ein kinematisches Modell der Folien 16 bis 30. Ein Drehfeld konstanter Amplitude läuft mit der Schlupffrequenz über zwei Rotorstäbe. Amplitude und Phase des Stabstroms folgen aus @eq:rotorstrom, Kräfte und Schleifenmoment aus @eq:schleifenmoment.
- *Teil B -- Hochlauf nach Kloss:* die Bewegungsgleichung @eq:bewegung mit dem Motormoment nach der Kloss'schen Gleichung @eq:kloss, einer konstanten oder quadratischen Lastkennlinie und einem Laststoß.
- *Teil C -- Referenz (ab Version 2):* die Asynchronmaschine „Induction Machine Squirrel Cage“ aus Simscape Electrical am starren Netz. Ihre Ersatzschaltbildparameter wurden so abgeglichen, dass Kippmoment und Kippschlupf mit Teil B übereinstimmen.

Die Teile A und B waren über die Parameter gekoppelt. Widerstand und Streuinduktivität der Leiterschleife wurden so gewählt, dass die $N_2 slash 2$ Schleifen des Käfigs beim Kippschlupf im Mittel genau das Kippmoment liefern; die Summe der Schleifenmomente ergab damit exakt die Kloss-Kennlinie. Beide Teile lagen in einem gemeinsamen Simulink-Modell aus Basisblöcken. Ein Auswerteskript zeichnete sieben Diagramme und führte acht Plausibilitätsprüfungen aus, ein weiteres animierte den Rotorquerschnitt mit Feld, Stabströmen und Kräften. Version 3 ergänzte ein Bedienfenster, in dem Lastkennlinie, Laststoß, Schlupf und Versatzwinkel $phi_2$ eingestellt werden konnten. Da die Teile A und B nur Simulink benötigten, liefen sie auch in MATLAB Online mit der Lizenz der Hochschule.

== Grenzen des Prototyps <sec:grenzen>

Vor der Weiterentwicklung wurde der Prototyp systematisch gegen die Folien und gegen die physikalischen Grundlagen geprüft. Diese Bestandsaufnahme ergab Schwächen, die sich durch Ergänzungen am bestehenden Modell nicht beheben ließen:

+ *Eingeschränktes Motormodell.* Die Kloss'sche Gleichung setzt einen verschwindenden Statorwiderstand und einen lastunabhängigen Luftspaltfluss voraus und enthält keine elektrische Dynamik (@sec:kennlinie). Ausgleichsvorgänge beim Einschalten kann sie grundsätzlich nicht zeigen. Wie groß dieser Unterschied ist, zeigte später das dynamische Modell: Beim direkten Einschalten erreicht das Luftspaltmoment kurzzeitig etwa 106~Nm, also rund das 1,5-Fache des Kippmoments, und wird zeitweise negativ.
+ *Drei getrennte Modelle derselben Maschine.* Die Teile A, B und C beschrieben denselben Motor mit unterschiedlichen Gleichungen und waren nur über abgeglichene Parameter verbunden. Widerstand und Streuinduktivität in Teil A waren Ersatzwerte einer einzelnen Schleife, weder Stab- noch Ersatzschaltbildwerte. Zudem setzte Teil A die Flussdichteamplitude konstant, obwohl der Luftspaltfluss beim Anlauf absinkt.
+ *Kein Aufbau wie im Labor.* Die Teile A und B kannten weder Netz noch Klemmen; elektrische Größen gab es nur in der Referenz (Teil C). Netz, Motor, Welle und Last waren keine eigenständigen Teile, die sich austauschen oder um Messgeräte ergänzen ließen.
+ *Lücken bei den Folien.* Ein Abgleich mit den Folien 16 bis 30 zeigte, dass mehrere Inhalte fehlten oder nur teilweise abgebildet waren: die Zerlegung des Feldzeigers in $B_perp$ und $B_parallel$ (Folie 16), der Änderungsvektor zur Bestimmung der Stromrichtung (Folie 17), Einzelbilder bei festen Feldwinkeln (Folien 18 bis 30), die Drehrichtung der Darstellung wie in den Folien sowie die Teilfelder der drei Stränge aus dem Drehfeld-Skript.
+ *Uneinheitliche Notation.* Der Prototyp bezeichnete die Lage der Rotorstäbe mit $phi_"el"$, das Skript verwendet dieses Zeichen für den Feldwinkel.

== Neukonzeption als Bausteinbibliothek <sec:neukonzeption>

Statt den Prototyp zu erweitern, wurde das Programm neu konzipiert. Grundlage war eine Spezifikation, die Bestandsaufnahme, Notation, Gleichungen, eine Abdeckungsmatrix für die Folien 16 bis 30, einen Bausteinkatalog sowie offene Fragen an den Verfasser und den Betreuer zusammenfasst. Die Dateien des Prototyps blieben unverändert; seine Teile leben als Vergleichsbausteine in der neuen Bibliothek weiter.

Leitidee der Neukonzeption ist, den Motor in Simulink so zusammenzustecken wie im Labor: Netz, Messgeräte, Motor, Welle und Last sind eigenständige Bausteine mit physikalischen Anschlüssen (@fig:aufbau). Jeder Baustein ist ein maskiertes Subsystem mit Einheiten, Prüfung der Wertebereiche und einer Hilfe, die Gleichungen und Quelle nennt. Der Motorbaustein „ASM Standard“ enthält unter seiner Maske die Bausteine Klemmbrett, Stator, Luftspalt-Drehfeld und Käfigläufer. Sie lassen sich auch einzeln verwenden, etwa um mit der Luftspalt-Sonde das Drehfeld direkt am Luftspalt abzugreifen.

#let farbe-quellen = rgb(255, 219, 168)
#let farbe-maschine = rgb(189, 219, 255)
#let farbe-mechanik = rgb(209, 235, 194)
#let farbe-mess = rgb(255, 250, 179)
#let baustein(fill, body) = box(
  width: 100%,
  inset: (x: 4pt, y: 7pt),
  radius: 2pt,
  stroke: 0.5pt + luma(90),
  fill: fill,
  align(center, {
    set par(justify: false)
    text(size: 8.5pt, body)
  }),
)
#let verbindung(beschriftung) = align(center + horizon, stack(
  spacing: 2pt,
  text(size: 7pt, beschriftung),
  text(size: 11pt, sym.arrow.l.r),
))

#figure(
  stack(
    spacing: 10pt,
    grid(
      columns: (1fr, 26pt, 1.2fr, 26pt, 1.1fr, 26pt, 1.1fr, 26pt, 1.3fr),
      align: horizon,
      baustein(farbe-quellen)[Netz 3\~ \ Sternpunkt],
      verbindung[el.],
      baustein(farbe-mess)[Leistungsmesser 3\~ \ Strommessung 3\~],
      verbindung[el.],
      baustein(farbe-maschine)[*ASM Standard* \ (Raumzeigermodell)],
      verbindung[mech.],
      baustein(farbe-mess)[Drehmoment\-messwelle],
      verbindung[mech.],
      baustein(farbe-mechanik)[Schwungmasse, Last, Laststoß, Drehzahlmesser],
    ),
    block(
      width: 100%,
      inset: 8pt,
      stroke: (paint: luma(120), thickness: 0.5pt, dash: "dashed"),
      stack(
        spacing: 6pt,
        align(left, text(size: 8pt, style: "italic")[unter der Maske von „ASM Standard“]),
        grid(
          columns: (1fr, 26pt, 1fr, 26pt, 1.2fr, 26pt, 1fr),
          align: horizon,
          baustein(farbe-maschine)[Klemmbrett \ (Stern/Dreieck)],
          verbindung[el.],
          baustein(farbe-maschine)[Stator \ $R_1$, $L_(1 sigma)$],
          verbindung[LS],
          baustein(farbe-maschine)[Luftspalt-Drehfeld \ $L_"h"$, $underline(psi)_"h"$],
          verbindung[LS],
          baustein(farbe-maschine)[Käfigläufer \ $R'_2$, $L'_(2 sigma)$, $J_"M"$],
        ),
      ),
    ),
  ),
  caption: [Aufbau eines Simulationsmodells aus Bausteinen der Bibliothek wie im Labor (oben) und Zerlegung des Motorbausteins (unten). Farben wie in der Bibliothek: Quellen orange, Maschine blau, Messgeräte gelb, Mechanik grün; el. = elektrischer, mech. = mechanischer Anschluss, LS = Luftspalt-Anschluss (eigene Darstellung)],
) <fig:aufbau>

Die Bibliothek umfasst 32 Bausteine in sechs Gruppen (@tab:bausteine). Neben den Bausteinen für den Laboraufbau gibt es Didaktik-Bausteine für die Inhalte der Folien und Referenzbausteine, mit denen das Motormodell geprüft wird.

#figure(
  caption: [Bausteingruppen der Bibliothek],
  table(
    columns: (auto, 1fr),
    inset: 8pt,
    align: (left + horizon, left + horizon),
    fill: (_, y) => if y == 0 { luma(220) } else { white },
    table.header([*Gruppe*], [*Bausteine*]),
    [Quellen], [Netz 3\~ (Phasenfolge, Nullphasenwinkel, Einschaltzeitpunkt, Innenimpedanz), Sternpunkt],
    [Maschine], [ASM Standard sowie zerlegt: Klemmbrett, Stator, Luftspalt-Drehfeld, Käfigläufer],
    [Mechanik], [Schwungmasse, Welle elastisch, Last konstant, Last Lüfter, Last Kennlinie, Laststoß, Reibung, Mechanischer Bezug],
    [Messgeräte], [Amperemeter, Voltmeter, Strom-, Spannungs- und Leistungsmessung 3\~, Drehmomentmesswelle, Drehzahlmesser, Luftspalt-Sonde, Schreiber],
    [Didaktik], [Ideales Drehfeld, Rotorstab-Sonde, Drehfeld-Anzeige, Spulenfelder, Kennlinienschreiber],
    [Referenz], [ASM Referenz (Simscape Electrical), ASM Kloss (quasistationär), Leiterschleife (Prototyp Teil A)],
  ),
) <tab:bausteine>

Umgesetzt wurde die Bibliothek in vier Phasen (@tab:zeitplan): zuerst ein Gerüst aus Ordnerstruktur, Katalog und Platzhalterblöcken mit korrekten Anschlüssen und Masken, dann der Motor, danach Netz, Mechanik und Messgeräte und zuletzt die Didaktik-Bausteine. Jede Phase schloss mit automatisierten Tests ab, die in den folgenden Phasen weiterliefen. Danach kam die Bedienoberfläche hinzu. In einer abschließenden Überarbeitung wurde der Programmcode einheitlich auf Englisch umgestellt, während alles, was der Anwender sieht, deutsch blieb. Außerdem lassen sich Simulationen seitdem auch ohne Oberfläche über eine Funktion mit vollständigem Parametersatz starten, die Kennzahlen des Hochlaufs und des Laststoßes sind fest definiert, und fachliche Testfälle mit Sollwert und Toleranz ergänzen die automatisierten Tests (@sec:stand). Bei Programmierung, Tests und Dokumentation wurde das KI-Werkzeug Claude Code eingesetzt; Art und Umfang der Nutzung sind in @KI angegeben. Spezifikation, Konventionen und Prüfergebnisse liegen dem Programm als Dokumentation bei (Ordner `doku`).

== Wesentliche Entwurfsentscheidungen <sec:entscheidungen>

=== Dynamisches Raumzeigermodell als Motormodell <sec:entsch-modell>

Der Motorbaustein rechnet mit dem dynamischen Raumzeigermodell aus @sec:raumzeiger. Es enthält das Ersatzschaltbild und die Kloss'sche Gleichung als Sonderfälle und bildet darüber hinaus die Ausgleichsvorgänge beim Einschalten und bei Laststößen ab. Die einfacheren Modelle des Prototyps wurden nicht verworfen, sondern als Referenzbausteine „ASM Kloss“ und „Leiterschleife“ beibehalten, damit sich die Modelle unmittelbar vergleichen lassen.

Dafür verwenden alle Modelle einen gemeinsamen Parametersatz. Die Ersatzschaltbildwerte aus Teil C des Prototyps ($R_1 = 0","5 thin Omega$, $L_(1 sigma) = L'_(2 sigma) = 9","902 thin "mH"$, $L_"h" = 0","25 thin "H"$, $R'_2 = 1","225 thin Omega$) sind so gewählt, dass Ersatzschaltbild und Kloss'sche Gleichung dasselbe Kippmoment von 71,55~Nm beim Kippschlupf $s_"K" = 0","2$ ergeben. Die Größen der Folien, also Stabströme, Kräfte und Momente einzelner Stäbe, berechnet die Rotorstab-Sonde aus den Zustandsgrößen des Motormodells. Die Summe der Momente aller 28 Stäbe stimmt dabei bis auf weniger als $10^(-3)$ des Kippmoments mit dem Luftspaltmoment überein. Die Anschauung der Folien und das Betriebsverhalten beruhen damit auf demselben Modell, nicht mehr auf drei getrennten.

=== Zerlegung des Motors und eigene Luftspalt-Domäne <sec:entsch-domaene>

Damit Stator, Luftspalt und Rotor eigenständige Bausteine sein können, braucht es eine Schnittstelle zwischen ihnen. Physikalisch koppeln Stator und Rotor nur über den Hauptfluss $underline(psi)_"h"$; es gilt die Durchflutungsbilanz $underline(i)_1 + underline(i)'_2 = underline(i)_mu = underline(psi)_"h" slash L_"h"$, und zwar für beide Achsen des Raumzeigers. Für diese Schnittstelle wurden vier Varianten verglichen (@tab:varianten).

#figure(
  caption: [Untersuchte Varianten für die Schnittstelle zwischen Stator, Luftspalt und Rotor],
  table(
    columns: (auto, 1.3fr, 1.7fr),
    inset: 8pt,
    align: (left + horizon, left + horizon, left + horizon),
    fill: (_, y) => if y == 0 { luma(220) } else { white },
    table.header([*Variante*], [*Schnittstelle*], [*Hauptnachteil*]),
    [A], [Simulink-Signale zwischen Subsystemen], [keine physikalische Kopplung, algebraische Schleifen, feste Verschaltungsreihenfolge],
    [B], [magnetische Standarddomäne, je Achse ein Anschluss], [zwei Anschlüsse je Schnittstelle, Umrechnung mit der Windungszahl in jedem Baustein, Verwechslung mit fremden Magnetik-Blöcken möglich],
    [C], [elektrisches Ersatzschaltbild in $alpha beta$-Koordinaten], [Spannungen an den $alpha beta$-Klemmen sind keine messbaren Größen, ein Voltmeter ließe sich aber anschließen],
    [D], [eigene Domäne „Luftspalt“: Across-Größe $underline(psi)_"h"$, Through-Größe $underline(i)$, je zweiachsig], [eigene Domäne muss gepflegt werden, nur mit eigenen Bausteinen verbindbar],
  ),
) <tab:varianten>

Gewählt wurde Variante D. Sie bildet die Physik der Vorlesung unmittelbar ab: Der Luftspalt führt das Drehfeld, und die Ströme beider Seiten erregen es gemeinsam. Die Knotenregel, die Simscape an jedem Anschluss aufstellt (@sec:simscape), ist hier genau die Durchflutungsbilanz. Jede Schnittstelle besteht aus einem einzigen Stecker, und die Luftspalt-Sonde wird wie ein Voltmeter parallel angeschlossen. Anders als bei den Standarddomänen in @tab:domaenen ist das Produkt aus Across- und Through-Größe hier keine Leistung; das wurde bewusst in Kauf genommen. Vor der Entscheidung bestätigte ein Machbarkeitstest, dass sich eine Domäne mit vektoriellen Größen in der verwendeten MATLAB-Version bauen und simulieren lässt.

=== Simscape Electrical statt Specialized Power Systems <sec:entsch-referenz>

Der in der Aufgabenstellung genannte Block „Asynchronous Machine SI Units“ gehört zu Specialized Power Systems. Diese Erweiterung war in der verwendeten Umgebung (MATLAB R2026b mit Simulink, Simscape und Simscape Electrical) nicht installiert. Als Referenzmaschine dient deshalb wie schon in Teil C des Prototyps der Block „Induction Machine Squirrel Cage“ aus Simscape Electrical. Er beruht wie die eigenen Bausteine auf physikalischen Netzwerken und lässt sich im selben Modell und sogar am selben Netzknoten betreiben wie der eigene Motor. Beim Hochlauf mit Laststoß weichen beide Modelle um höchstens 0,026~% der Synchrondrehzahl in der Drehzahl und um höchstens 0,043~% des Kippmoments im Wellenmoment voneinander ab.

=== Darstellung wie in den Folien <sec:entsch-darstellung>

In den Folien liegt die Achse des Strangs U oben, das Feld dreht im Uhrzeigersinn, und ein Stabstrom aus der Zeichenebene heraus gilt als positiv (@fig:querschnitt). Mathematisch positiv wäre dagegen die Drehung gegen den Uhrzeigersinn. Das Programm rechnet deshalb intern mathematisch positiv in der $alpha beta$-Ebene und spiegelt erst bei der Darstellung. Alle Querschnittsbilder erscheinen so wie in den Folien, ohne dass Gleichungen des Modells angepasst werden müssen. Auch die Notation folgt dem Skript. Dabei steht $phi_"el"$ ausschließlich für den Feldwinkel, die Lage eines Stabes heißt $gamma_k$, und die Polpaarzahl wird in beiden Skripten einheitlich mit $p$ bezeichnet.

Unstimmigkeiten in den Unterlagen werden dokumentiert, nicht stillschweigend korrigiert. Dazu gehören das Vorzeichen im Kraftgesetz von Folie 15 (@sec:kraft) und eine um $180 degree$ verschobene Bezugsachse zwischen Formel und Bild in den Drehfeld-Folien. Eine bewusste Abweichung betrifft die Kraftpfeile: Die Folien zeichnen mit einem homogenen Feld auch einen radialen Kraftanteil. Das Programm zeigt nur die tangentiale Kraft, die im Motor mit radialem Luftspaltfeld das Drehmoment bildet.

=== Numerische Robustheit <sec:entsch-numerik>

Drei Befunde aus den Modellprüfungen haben den inneren Aufbau der Bausteine geprägt:

- *Rotorgleichung im rotorfesten System.* In der ersten Fassung wurde die Rotorspannungsgleichung statorfest gelöst. Das Trapezverfahren des Solvers `ode23t` verfälscht die Frequenz einer 50-Hz-Schwingung bei der Schrittweite $h$ um etwa $(omega_1 h)^2 slash 12 approx 8 dot 10^(-5)$. Dieser Fehler wirkt direkt auf die Schlupffrequenz und wird mit $1 slash s$ verstärkt: Bei $s = 0","02$ war das Moment um 0,44~% zu groß, die Leerlaufdrehzahl lag bei 1500,1 statt $1500 thin "min"^(-1)$. Seitdem löst der Käfigläufer seine Gleichung intern rotorfest; das ist mathematisch gleichwertig und senkt die Abweichung vom Ersatzschaltbild auf etwa 0,02~% (im Stillstand 0,06~%), die Leerlaufdrehzahl beträgt exakt $1500 thin "min"^(-1)$.
- *Ereignisfreie Gleichungen.* Funktionen wie `atan2` in den Simscape-Gleichungen lösten Nulldurchgangsereignisse aus, nach denen der Solver neu initialisiert. Daran scheiterte die Referenzmaschine: Im Vergleichsmodell blieb die Simulation bei $t = 10","4 thin "ms"$ stehen. Seitdem enthalten die Simscape-Gleichungen der Bibliothek keine Sprünge und keine Fallunterscheidungen über Variablen; Vorzeichen werden mit $tanh$ geglättet, Winkel in Simulink berechnet.
- *Mittelwerte in Simulink.* Effektivwerte und gleitende Leistungsmittelwerte benötigten in Simscape sehr viel Speicher für den Verlauf. Sie werden deshalb in Simulink gebildet.

=== Lauffähigkeit und Wartbarkeit <sec:entsch-wartung>

Die Rechenkerne der Didaktik-Bausteine sind als MATLAB-System-Objekte mit interpretierter Ausführung umgesetzt. Damit braucht die Bibliothek keinen C-Compiler und kann, wie schon der Prototyp, auch in MATLAB Online und auf Laborrechnern genutzt werden.

Einzige Quelle für Anschlüsse, Maskenparameter, Wertebereiche und Hilfetexte aller Bausteine ist ein Bausteinkatalog in Form einer MATLAB-Funktion. Ein Skript erzeugt daraus die Simulink-Bibliothek, und die Tests prüfen die Bibliothek gegen den Katalog. Die Bibliotheksdateien werden nie von Hand bearbeitet. Das hat auch einen praktischen Grund: Simulink-Dateien aus R2026b lassen sich in älteren Versionen nicht öffnen. Vorgesehen ist deshalb, Bibliothek und Beispielmodelle dort aus den Quellen neu zu erzeugen; erprobt ist dieser Weg bisher nicht (@sec:stand).

=== Bedienoberfläche <sec:entsch-app>

Wer mit der Bibliothek arbeitet, muss mit Masken, Simscape-Netzwerken und Bus-Signalen umgehen können. Für Anwender, die nur simulieren und auswerten wollen, entstand deshalb die Bedienoberfläche ASMApp (@fig:asmapp). Sie greift die Idee des Bedienfensters aus Version 3 des Prototyps auf, setzt aber auf die neue Bibliothek. Ihr Aufbau folgt dem Labor von links nach rechts: Netz, Motor, Welle und Last, darunter Ausgaben und Simulationsparameter. In der Betriebsart „Laboraufbau Motor“ simuliert sie Hochlauf und Laststoß, in der Betriebsart „Folien 16–30“ die Leiterschleife bei stehendem Rotor. Die Wertebereiche der Eingabefelder stammen aus dem Bausteinkatalog. Die Parameter werden nur für den jeweiligen Simulationslauf übergeben; die zugrunde liegenden Beispielmodelle bleiben unverändert.

#figure(
  image("../Bilder/Entstehung/asmapp_bedienoberflaeche.png", width: 100%),
  caption: [Bedienoberfläche ASMApp in der Betriebsart „Laboraufbau Motor“ nach einer Simulation mit den Standardwerten: Hochlauf mit Lüfterlast und Laststoß bei $t = 1 thin "s"$ (eigene Darstellung)],
) <fig:asmapp>

=== Beispielwerte statt Datenblattwerte <sec:entsch-parameter>

Alle Zahlenwerte gehören zu einem fiktiven vierpoligen 4-kW-Normmotor und sind im Programm durchgehend als Beispielwerte gekennzeichnet. Zwei Folgen davon sind bekannt und dokumentiert. Erstens liefert das Modell mit einfachem Käfig ein Anlaufmoment von nur etwa dem 1,1-Fachen des Bemessungsmoments, während reale Käfigläufer durch Stromverdrängung ein deutlich höheres Anlaufmoment erreichen (@sec:kennlinie). Zweitens stellt sich bei Bemessungsmoment eine Drehzahl von $1445 thin "min"^(-1)$ statt der angenommenen Bemessungsdrehzahl von $1440 thin "min"^(-1)$ ein, weil die Parameter auf Kippmoment und Kippschlupf abgeglichen sind und nicht auf den Bemessungspunkt.

== Aktueller Stand und offene Punkte <sec:stand>

Zum Stand dieser Arbeit umfasst das Programm die Bibliothek mit 32 Bausteinen, sechs Beispielmodelle, die Bedienoberfläche und 96 automatisierte Tests, davon zehn für die Bedienoberfläche. Ein Teil dieser Tests vergleicht das Motormodell mit dem #acr("ESB") und der Referenzmaschine aus Simscape Electrical. Hinzu kommen 16 fachliche Prüfungen, die Ergebnisse der Leiterschleife, des Hochlaufs nach Kloss und des dynamischen Motormodells mit analytisch berechneten Sollwerten vergleichen. Im abschließenden Prüflauf bestanden alle 96 Tests und alle 16 fachlichen Prüfungen; drei weitere Größen werden nur zur Information ausgegeben. Diese Vergleiche sind Konsistenzprüfungen des Modells und keine experimentelle Validierung, da keine Messungen an einem realen Motor vorliegen. Die in @sec:grenzen genannten Lücken bei den Folien 16 bis 30 sind geschlossen. Entwickelt und getestet wurde mit MATLAB R2026b.

Offen sind derzeit folgende Punkte:

- *Ältere MATLAB-Versionen:* Ziel ist die Lauffähigkeit ab R2023b. Die verwendeten Funktionen wurden darauf durchgesehen, ein Test in dieser Version steht aber noch aus.
- *Fragen an den Betreuer:* das Vorzeichen und das Zeitargument in Folie 15, die Bezugsachse der Drehfeld-Folien, die Darstellung des radialen Kraftanteils und die Frage, ob zusätzlich zum fiktiven Beispielmotor ein konkreter Labormotor als zweiter Parametersatz hinterlegt werden soll.
- *Erweiterungen außerhalb des Umfangs:* Stromverdrängung bzw. Doppelkäfig für ein realistisches Anlaufmoment, Oberwellen für das Sattelmoment, Sättigung und Eisenverluste im Motormodell sowie Stern-Dreieck-Schalter, Frequenzumrichter, Sanftanlauf und Getriebe als weitere Bausteine. Die Bibliothek ist so angelegt, dass solche Bausteine über den Katalog ergänzt werden können.
// TODO: Punkte aktualisieren, sobald die Fragen mit dem Betreuer geklärt sind.
// TODO: Überleitung zu den folgenden Kapiteln (Umsetzung, Validierung) ergänzen,
// sobald deren Gliederung feststeht.
