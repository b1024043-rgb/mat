import { StyleSheet, View } from "react-native";


export default function QuestionScreen() {
    return (
        <View style={styles.container}> 
            <View style={styles.progressTrack}>
                <View style={styles.progressFill} />

            </View>

        </View>
    );
}

const styles = StyleSheet.create({
    container: {

        flex: 1,//画面いっぱいに表示する
        backgroundColor: '#E5E5EA'//Figmaで指定された背景色
        //alignItems: 'center',//左右：真ん中
        // justifyContent: 'center',//上下：真ん中
    },
    progressTrack: {  //進捗バーの背景
        marginTop: 91,
        marginHorizontal: 20,
        height: 8,
        borderRadius: 2,
        backgroundColor: 'rgba(120, 120, 120, 0.2)'
    },
    progressFill: {  //進捗バーの塗りつぶし
        width: '12.5%',//進捗バーの塗りつぶしの幅を指定（例：12.5%）
        height: '100%',
        borderRadius: 2,
        backgroundColor: '#0088FF'
    }
});