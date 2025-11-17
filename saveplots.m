
saveas(gcf, 'confusion_ffnn.png');               

figure(2); saveas(gcf, 'far_frr_curve.png');


fid = fopen('metrics.txt','w');
fprintf(fid,'FFNN accuracy: %.2f%%\n',100*acc);
fprintf(fid,'SVM accuracy : %.2f%%\n',100*accSVM);
fprintf(fid,'Mean EER     : %.2f%%\n',100*mean(EER));
fclose(fid);
