import org.kde.plasma.plasma5support as P5
P5.DataSource { engine: "executable"; connectedSources: []; onNewData: (s, d) => disconnectSource(s); function wykonaj(c) { connectSource(c) } }
