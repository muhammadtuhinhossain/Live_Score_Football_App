import 'package:cloud_firebase/cloud_Firebase/model/football_match.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {

  final String _footballCollectionName='Football';

  BannerAd? _bannerAd;


  void _loadAd() async {
    // Get an AnchoredAdaptiveBannerAdSize before loading the ad.
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(
      MediaQuery.sizeOf(context).width.truncate(),
    );

    if (size == null) {
      // Unable to get width of anchored banner.
      return;
    }

    BannerAd(
      adUnitId: "ca-app-pub-3940256099942544/9214589741",
      request: const AdRequest(),
      size: size,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          // Called when an ad is successfully received.
          debugPrint("Ad was loaded.");
          setState(() {
            _bannerAd = ad as BannerAd;
          });
        },
        onAdFailedToLoad: (ad, err) {
          // Called when an ad request failed.
          debugPrint("Ad failed to load with error: $err");
          ad.dispose();
        },
      ),
    ).load();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_){
      _loadAd();
    });
  }
  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _bannerAd?.dispose();
  }


  // bool _getMatchesInProgress = false;
  // List<FootballMatch> _footballMatchesList = [];
  //
  // @override
  // void initState() {
  //   super.initState();
  //   _getFootballMatches();
  // }
  //
  // // One time get operation
  // Future<void> _getFootballMatches() async {
  //   _footballMatchesList.clear();
  //   _getMatchesInProgress = true;
  //   setState(() {});
  //
  //   QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore
  //       .instance
  //       .collection('Football')
  //       .get();
  //   for (QueryDocumentSnapshot doc in snapshot.docs) {
  //     _footballMatchesList.add(
  //       FootballMatch.fromJson(doc.id, doc.data() as Map<String, dynamic>),
  //     );
  //   }
  //   _getMatchesInProgress = false;
  //   setState(() {});
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Home page'),
      actions: [
        IconButton(onPressed: _onTapLogout, icon: Icon(Icons.logout)),
      ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance.collection(_footballCollectionName).snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> asyncSnapshot) {
                if(asyncSnapshot.connectionState == .waiting){
                  return Center(child: CircularProgressIndicator());
                }
                if(asyncSnapshot.hasError){
                  return Center(child: Text(asyncSnapshot.error.toString()));
                }
                if(asyncSnapshot.hasData == false){
                  return Center(child: Text('No data available'));
                }

                List<FootballMatch> footballMatchesList=[];
                for (QueryDocumentSnapshot doc in asyncSnapshot.data!.docs) {
                  footballMatchesList.add(
                        FootballMatch.fromJson(doc.id, doc.data() as Map<String, dynamic>),
                      );
                    }
                return ListView.separated(
                  itemCount: footballMatchesList.length,
                    itemBuilder: (context, index){
                    final FootballMatch match=footballMatchesList[index];
                    return Dismissible(
                      key: Key(match.id),
                      onDismissed: (_){
                        _deleteMatchItem(match.id);
                      },
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 8,
                          backgroundColor: match.isRunning? Colors.green : Colors.grey,
                        ),
                        title: Text('${match.team1Name}-${match.team2Name}'),
                        subtitle: Text('Winner team: ${match.winnerTeam}'),
                        trailing: Text('${match.team1Score}-${match.team2Score}', style: TextStyle(fontSize: 20),),
                      ),
                    );
                    },
                    separatorBuilder: (_,_){
                    return Divider(height: 8,);
                    },
                );
              }
            ),
          ),
          if (_bannerAd != null)
          SizedBox(
          width: _bannerAd!.size.width.toDouble(),
          height: _bannerAd!.size.height.toDouble(),
          child: AdWidget(ad: _bannerAd!),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(onPressed: (){
        _onTapAddButton();
        throw Exception();
      },child: Icon(Icons.add),),
    );
  }

  void _onTapAddButton(){
    try {
      FootballMatch newFootballMatch=FootballMatch(
          id: 'argvsuru',
          team1Name: 'Argentina',
          team2Name: 'Uruguay',
          winnerTeam: '',
          team1Score: 2,
          team2Score: 4,
          isRunning: true,
      );
      FirebaseFirestore.instance
          .collection(_footballCollectionName)
          .doc(newFootballMatch.id)
          .set(newFootballMatch.toJson());
    } on Exception catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()))
      );
    }
  }

  void _deleteMatchItem(String docId)async{
    try {
      await FirebaseFirestore.instance
          .collection(_footballCollectionName)
          .doc(docId)
          .delete();
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Item deleted'))
      );
    } on Exception catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()))
      );
    }
  }

  void _onTapLogout(){
    FirebaseAuth.instance.signOut();
  }
}
